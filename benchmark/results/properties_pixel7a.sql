WITH imp AS (
 SELECT ts, dur, display_frame_token, jank_type, present_type, jank_tag, on_time_finish,
 ts - lag(ts) OVER (ORDER BY ts) AS delta
 FROM actual_frame_timeline_slice
 WHERE layer_name like '%ImpellerSurface%' AND upid IN (SELECT DISTINCT upid FROM actual_frame_timeline_slice WHERE layer_name like '%com.example.fastlottie_example%')
), display AS (
 SELECT display_frame_token, MAX(ts+dur) AS shown FROM actual_frame_timeline_slice
 WHERE layer_name IS NULL AND dur > 0 GROUP BY display_frame_token
), data AS (
 SELECT imp.*,shown,
 SUM(CASE WHEN delta > 210000000 THEN 1 ELSE 0 END) OVER (ORDER BY ts) AS batch,
 shown-lag(shown) OVER (ORDER BY ts) AS gap
 FROM imp LEFT JOIN display USING (display_frame_token)
)
SELECT batch, COUNT(*) frames, ROUND((MAX(ts)-MIN(ts))/1e9,3) seconds,
 SUM(jank_type!='None') AS flagged, SUM(jank_tag='Buffer Stuffing') AS buffer_stuffing, SUM(jank_tag='Self Jank') AS selfjank,
 SUM(present_type LIKE 'Late%') AS late, SUM(present_type LIKE 'Dropped%') AS dropped,
 SUM(on_time_finish=0) AS missed, COUNT(DISTINCT shown) AS shown,
 SUM(gap>16666666 AND delta<=210000000) AS gaps,
 ROUND(MAX(CASE WHEN delta<=210000000 THEN gap END)/1e6,2) AS maxGapMs
FROM data GROUP BY batch ORDER BY batch
