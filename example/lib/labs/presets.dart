/// Short, editable examples for the JSON editor.
Map<String, dynamic> sourcePreset(String name) {
  if (name == 'Time remap') {
    final loop = sourcePreset('Expression');
    return {
      ...loop,
      'assets': [
        {'id': 'loop', 'layers': loop['layers']},
      ],
      'layers': [
        {
          'ty': 0,
          'ind': 1,
          'refId': 'loop',
          'ip': 0,
          'op': 120,
          'st': 0,
          'w': 240,
          'h': 240,
          'ks': {},
          'tm': {
            'a': 1,
            'k': [
              {
                't': 0,
                's': [0],
              },
              {
                't': 60,
                's': [2.75],
              },
              {
                't': 120,
                's': [0],
              },
            ],
          },
        },
      ],
    };
  }
  Map<String, dynamic> fixed(Object value) => {'a': 0, 'k': value};
  final linked = name == 'Expression';
  return {
    'v': '5.12.2',
    'w': 240,
    'h': 240,
    'ip': 0,
    'op': 120,
    'fr': 40,
    'layers': [
      {
        'ty': 4,
        'ind': 1,
        'ip': 0,
        'op': 120,
        'st': 0,
        'ks': {
          'p': fixed([120, 120]),
          'r': {
            'a': 1,
            'k': [
              {
                't': 0,
                's': [-9],
              },
              {
                't': 60,
                's': [9],
              },
              {
                't': 120,
                's': [-9],
              },
            ],
          },
        },
        if (name == 'Inner shadow')
          'sy': [
            {
              'ty': 2,
              'd': fixed(16),
              'a': fixed(45),
              'o': fixed(50),
              'c': fixed([.1, .03, .48]),
            },
          ],
        if (name == 'Fill effect')
          'ef': [
            {
              'ty': 21,
              'mn': 'ADBE Fill',
              'en': 1,
              'ef': [
                for (final type in [10, 7, 2, 7, 0, 0])
                  {
                    'ty': type,
                    'v': fixed(type == 2 ? [.04, .66, .48, 1] : 0),
                  },
                {
                  'ty': 0,
                  'v': {
                    'a': 1,
                    'k': [
                      {
                        't': 0,
                        's': [0],
                      },
                      {
                        't': 60,
                        's': [1],
                      },
                      {
                        't': 120,
                        's': [0],
                      },
                    ],
                  },
                },
              ],
            },
          ],
        'shapes': [
          for (final i in [-1, 1])
            {
              'ty': 'gr',
              'nm': i < 0 ? 'Driver' : 'Follower',
              'it': [
                for (final (x, y, w, h, color) in [
                  (-3, -12, 12, 12, [1, 1, 1]),
                  (5, 0, 48, 68, [.14, .07, .26]),
                  (0, 0, 94, 122, [1, 1, 1]),
                ])
                  {
                    'ty': 'gr',
                    'it': [
                      {
                        'ty': 'el',
                        'p': fixed([x, y]),
                        's': fixed([w, h]),
                      },
                      {'ty': 'fl', 'c': fixed(color), 'o': fixed(100)},
                    ],
                  },
                {
                  'ty': 'tr',
                  'p': fixed([i * 48, 0]),
                  's': i < 0
                      ? {
                          'a': 1,
                          'k': [
                            for (final t in [0, 30, 34, 38, 86, 90, 94, 120])
                              {
                                't': t,
                                's': [100, t == 34 || t == 90 ? 6 : 100],
                              },
                          ],
                        }
                      : {
                          ...fixed([100, 100]),
                          if (linked) 'x': r"var $bm_rt; $bm_rt = content('Driver').transform.scale;",
                        },
                },
              ],
            },
        ],
      },
    ],
  };
}
