-- One benchmark process per trace. Use the middle 360 slices per stage.
WITH stages AS (
  SELECT t.utid, s.name, s.ts, s.dur,
         row_number() OVER (PARTITION BY s.name ORDER BY s.ts) AS rn
  FROM slice s
  JOIN thread_track tr ON s.track_id = tr.id
  JOIN thread t USING (utid)
  JOIN process p USING (upid)
  WHERE p.name = 'dev.fastvector.fastsvg_onscreen_bench'
    AND s.name IN ('Animator::BeginFrame', 'SurfaceFrame::Encode', 'GPURasterizer::Draw')
), states AS (
  SELECT a.name, a.ts, a.dur, s.state,
         min(a.ts + a.dur, s.ts + s.dur) - max(a.ts, s.ts) AS overlap_ns
  FROM stages a JOIN thread_state s USING (utid)
  WHERE a.rn BETWEEN 61 AND 420
    AND s.ts < a.ts + a.dur AND s.ts + s.dur > a.ts
), breakdown AS (
  SELECT name, ts, dur,
         sum(CASE WHEN state = 'Running' THEN overlap_ns ELSE 0 END) AS cpu,
         sum(CASE WHEN state LIKE 'R%' AND state != 'Running' THEN overlap_ns ELSE 0 END) AS ready
  FROM states GROUP BY name, ts, dur
)
SELECT name, dur > 8000000 AS over_8ms, count(*) AS slices,
       round(avg(dur)/1e6, 2) AS elapsed_ms,
       round(avg(cpu)/1e6, 2) AS cpu_ms,
       round(avg(ready)/1e6, 2) AS runnable_ms
FROM breakdown GROUP BY name, over_8ms;
