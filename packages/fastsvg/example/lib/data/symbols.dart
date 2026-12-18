final class IconSpec {
  const IconSpec(this.name, this.svg);
  final String name;
  final String svg;
}

const _iconHead =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="24" height="24" fill="none">';

/// 24 multi-layer icons authored with `data-role="primary|secondary|tertiary"`,
/// `currentColor`, and CSS `var(--accent)` tokens for instant SF-Symbols
/// monochrome / hierarchical / palette rendering.
final List<IconSpec> semanticIcons = [
  const IconSpec(
    'Shield Check',
    '$_iconHead'
        '<path data-role="secondary" d="M12 2.5 L20 5.5 V11.5 C20 16.5 16.5 20 12 21.5 C7.5 20 4 16.5 4 11.5 V5.5 Z" fill="currentColor" fill-opacity="0.22"/>'
        '<path data-role="primary" d="M12 2.5 L20 5.5 V11.5 C20 16.5 16.5 20 12 21.5 C7.5 20 4 16.5 4 11.5 V5.5 Z" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"/>'
        '<path data-role="tertiary" d="M8.5 12.2 L10.9 14.6 L15.8 9.5" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
        '</svg>',
  ),
  const IconSpec(
    'Notification',
    '$_iconHead'
        '<path data-role="secondary" d="M6 16 V10 A6 6 0 0 1 18 10 V16 L20 18 H4 Z" fill="currentColor" fill-opacity="0.22"/>'
        '<path data-role="primary" d="M6 16 V10 A6 6 0 0 1 18 10 V16 L20 18 H4 Z" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"/>'
        '<path data-role="tertiary" d="M9.5 18 A2.5 2.5 0 0 0 14.5 18" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/>'
        '<circle data-role="tertiary" cx="18" cy="6" r="2.6" fill="var(--accent, #F43F5E)"/>'
        '</svg>',
  ),
  const IconSpec(
    'Cloud Sync',
    '$_iconHead'
        '<path data-role="secondary" d="M6.5 18 H17.5 A4 4 0 0 0 18 10.1 A5.5 5.5 0 0 0 7.4 8.5 A4.5 4.5 0 0 0 6.5 18 Z" fill="currentColor" fill-opacity="0.22"/>'
        '<path data-role="primary" d="M6.5 18 H17.5 A4 4 0 0 0 18 10.1 A5.5 5.5 0 0 0 7.4 8.5 A4.5 4.5 0 0 0 6.5 18 Z" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"/>'
        '<path data-role="tertiary" d="M10 13.5 L12 11.5 L14 13.5 M12 11.5 V16" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"/>'
        '</svg>',
  ),
  const IconSpec(
    'Wallet',
    '$_iconHead'
        '<rect data-role="secondary" x="3" y="6" width="18" height="13" rx="3" fill="currentColor" fill-opacity="0.2"/>'
        '<rect data-role="primary" x="3" y="6" width="18" height="13" rx="3" stroke="currentColor" stroke-width="1.8"/>'
        '<path data-role="tertiary" d="M15 10.5 H21 V14.5 H15 A2 2 0 0 1 15 10.5 Z" fill="currentColor" fill-opacity="0.35" stroke="currentColor" stroke-width="1.6"/>'
        '<circle data-role="tertiary" cx="15.6" cy="12.5" r="0.9" fill="currentColor"/>'
        '</svg>',
  ),
  const IconSpec(
    'Analytics',
    '$_iconHead'
        '<rect data-role="tertiary" x="4" y="13" width="3.5" height="7" rx="1" fill="currentColor" fill-opacity="0.35"/>'
        '<rect data-role="secondary" x="10.2" y="9" width="3.5" height="11" rx="1" fill="currentColor" fill-opacity="0.55"/>'
        '<rect data-role="primary" x="16.5" y="4.5" width="3.5" height="15.5" rx="1" fill="currentColor"/>'
        '<path data-role="primary" d="M3 20.5 H21" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/>'
        '</svg>',
  ),
  const IconSpec(
    'CPU Chip',
    '$_iconHead'
        '<rect data-role="secondary" x="6" y="6" width="12" height="12" rx="2.5" fill="currentColor" fill-opacity="0.22" stroke="currentColor" stroke-width="1.8"/>'
        '<rect data-role="primary" x="9.5" y="9.5" width="5" height="5" rx="1" fill="currentColor"/>'
        '<path data-role="tertiary" d="M9 3 V6 M15 3 V6 M9 18 V21 M15 18 V21 M3 9 H6 M3 15 H6 M18 9 H21 M18 15 H21" stroke="currentColor" stroke-width="1.7" stroke-linecap="round"/>'
        '</svg>',
  ),
  const IconSpec(
    'Layers',
    '$_iconHead'
        '<path data-role="primary" d="M12 3 L21 7.5 L12 12 L3 7.5 Z" fill="currentColor" fill-opacity="0.35" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round"/>'
        '<path data-role="secondary" d="M3 12 L12 16.5 L21 12" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>'
        '<path data-role="tertiary" d="M3 16.5 L12 21 L21 16.5" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>'
        '</svg>',
  ),
  const IconSpec(
    'Compass',
    '$_iconHead'
        '<circle data-role="secondary" cx="12" cy="12" r="9" fill="currentColor" fill-opacity="0.18" stroke="currentColor" stroke-width="1.8"/>'
        '<polygon data-role="primary" points="15.8,8.2 13.6,13.6 8.2,15.8 10.4,10.4" fill="currentColor" fill-opacity="0.85"/>'
        '<circle data-role="tertiary" cx="12" cy="12" r="1.2" fill="#FFFFFF"/>'
        '</svg>',
  ),
  const IconSpec(
    'Vault Lock',
    '$_iconHead'
        '<path data-role="tertiary" d="M8 10 V7 A4 4 0 0 1 16 7 V10" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/>'
        '<rect data-role="secondary" x="5" y="10" width="14" height="10.5" rx="2.5" fill="currentColor" fill-opacity="0.22" stroke="currentColor" stroke-width="1.8"/>'
        '<circle data-role="primary" cx="12" cy="14.5" r="1.6" fill="currentColor"/>'
        '<path data-role="primary" d="M12 16 V18" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/>'
        '</svg>',
  ),
  const IconSpec(
    'Rocket',
    '$_iconHead'
        '<path data-role="secondary" d="M14 4 C17.5 4 20 6.5 20 10 C17 13 13 15 10 15 L9 14 C9 11 11 7 14 4 Z" fill="currentColor" fill-opacity="0.25" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round"/>'
        '<circle data-role="primary" cx="15" cy="9" r="1.6" fill="currentColor"/>'
        '<path data-role="tertiary" d="M9 14 L5.5 14.5 L4.5 19.5 L9.5 18.5 L10 15" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round"/>'
        '</svg>',
  ),
  const IconSpec(
    'Heart Pulse',
    '$_iconHead'
        '<path data-role="secondary" d="M12 20 C12 20 4 14.8 4 9.2 A4.5 4.5 0 0 1 12 6.4 A4.5 4.5 0 0 1 20 9.2 C20 14.8 12 20 12 20 Z" fill="currentColor" fill-opacity="0.22" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"/>'
        '<path data-role="primary" d="M6.5 12 H9.3 L10.8 9.2 L13.2 14.8 L14.7 12 H17.5" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>'
        '</svg>',
  ),
  const IconSpec(
    'Sparkles',
    '$_iconHead'
        '<path data-role="primary" d="M12 3 L13.8 8.7 L19.5 10.5 L13.8 12.3 L12 18 L10.2 12.3 L4.5 10.5 L10.2 8.7 Z" fill="currentColor" fill-opacity="0.3" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/>'
        '<path data-role="tertiary" d="M18.5 15 L19.3 17.2 L21.5 18 L19.3 18.8 L18.5 21 L17.7 18.8 L15.5 18 L17.7 17.2 Z" fill="currentColor"/>'
        '</svg>',
  ),
  const IconSpec(
    'Globe',
    '$_iconHead'
        '<circle data-role="secondary" cx="12" cy="12" r="9" fill="currentColor" fill-opacity="0.16" stroke="currentColor" stroke-width="1.8"/>'
        '<ellipse data-role="primary" cx="12" cy="12" rx="4.2" ry="9" stroke="currentColor" stroke-width="1.6"/>'
        '<path data-role="tertiary" d="M3.5 9.5 H20.5 M3.5 14.5 H20.5" stroke="currentColor" stroke-width="1.5"/>'
        '</svg>',
  ),
  const IconSpec(
    'Map Pin',
    '$_iconHead'
        '<path data-role="secondary" d="M12 21 C12 21 18.5 15.2 18.5 10 A6.5 6.5 0 1 0 5.5 10 C5.5 15.2 12 21 12 21 Z" fill="currentColor" fill-opacity="0.22" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"/>'
        '<circle data-role="primary" cx="12" cy="10" r="2.6" fill="currentColor"/>'
        '</svg>',
  ),
  const IconSpec(
    'Sliders',
    '$_iconHead'
        '<path data-role="tertiary" d="M4 7 H20 M4 12 H20 M4 17 H20" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/>'
        '<circle data-role="primary" cx="9" cy="7" r="2.2" fill="currentColor"/>'
        '<circle data-role="secondary" cx="15.5" cy="12" r="2.2" fill="currentColor"/>'
        '<circle data-role="primary" cx="10.5" cy="17" r="2.2" fill="currentColor"/>'
        '</svg>',
  ),
  const IconSpec(
    'Terminal',
    '$_iconHead'
        '<rect data-role="secondary" x="3" y="4.5" width="18" height="15" rx="2.8" fill="currentColor" fill-opacity="0.18" stroke="currentColor" stroke-width="1.8"/>'
        '<path data-role="primary" d="M7.5 9.5 L10.5 12 L7.5 14.5" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"/>'
        '<path data-role="tertiary" d="M12.5 14.5 H16.5" stroke="currentColor" stroke-width="1.9" stroke-linecap="round"/>'
        '</svg>',
  ),
  const IconSpec(
    'Trophy',
    '$_iconHead'
        '<path data-role="secondary" d="M7 4 H17 V10 A5 5 0 0 1 7 10 Z" fill="currentColor" fill-opacity="0.25" stroke="currentColor" stroke-width="1.8"/>'
        '<path data-role="tertiary" d="M7 6 H4.5 A2.5 2.5 0 0 0 7 11 M17 6 H19.5 A2.5 2.5 0 0 1 17 11" stroke="currentColor" stroke-width="1.7" stroke-linecap="round"/>'
        '<path data-role="primary" d="M12 15 V19 M8.5 19.5 H15.5" stroke="currentColor" stroke-width="1.9" stroke-linecap="round"/>'
        '</svg>',
  ),
  const IconSpec(
    'Wi-Fi',
    '$_iconHead'
        '<path data-role="tertiary" d="M3.5 9.2 A12 12 0 0 1 20.5 9.2" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/>'
        '<path data-role="secondary" d="M6.8 12.6 A7.5 7.5 0 0 1 17.2 12.6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/>'
        '<path data-role="primary" d="M10 15.8 A3 3 0 0 1 14 15.8" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/>'
        '<circle data-role="primary" cx="12" cy="18.8" r="1.4" fill="currentColor"/>'
        '</svg>',
  ),
  const IconSpec(
    'Battery',
    '$_iconHead'
        '<rect data-role="secondary" x="2.5" y="7" width="16.5" height="10" rx="2.2" fill="currentColor" fill-opacity="0.18" stroke="currentColor" stroke-width="1.8"/>'
        '<rect data-role="primary" x="5" y="9.5" width="9.5" height="5" rx="1" fill="currentColor"/>'
        '<path data-role="tertiary" d="M21 10 V14" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>'
        '</svg>',
  ),
  const IconSpec(
    'Calendar',
    '$_iconHead'
        '<rect data-role="secondary" x="3.5" y="5.5" width="17" height="15" rx="2.5" fill="currentColor" fill-opacity="0.18" stroke="currentColor" stroke-width="1.8"/>'
        '<path data-role="tertiary" d="M3.5 10 H20.5 M8 3.5 V7 M16 3.5 V7" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/>'
        '<rect data-role="primary" x="7.5" y="13" width="3.5" height="3.5" rx="0.8" fill="currentColor"/>'
        '</svg>',
  ),
  const IconSpec(
    'Camera',
    '$_iconHead'
        '<path data-role="secondary" d="M4 8.5 H7.2 L9 6 H15 L16.8 8.5 H20 A2 2 0 0 1 22 10.5 V18 A2 2 0 0 1 20 20 H4 A2 2 0 0 1 2 18 V10.5 A2 2 0 0 1 4 8.5 Z" fill="currentColor" fill-opacity="0.2" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"/>'
        '<circle data-role="primary" cx="12" cy="13.8" r="3.4" stroke="currentColor" stroke-width="1.8"/>'
        '<circle data-role="tertiary" cx="17.8" cy="11.4" r="0.9" fill="currentColor"/>'
        '</svg>',
  ),
  const IconSpec(
    'Folder',
    '$_iconHead'
        '<path data-role="secondary" d="M3 7 A2 2 0 0 1 5 5 H9.5 L11.5 7.5 H19 A2 2 0 0 1 21 9.5 V17.5 A2 2 0 0 1 19 19.5 H5 A2 2 0 0 1 3 17.5 Z" fill="currentColor" fill-opacity="0.24" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"/>'
        '<path data-role="primary" d="M7.5 13.5 H16.5" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/>'
        '</svg>',
  ),
  const IconSpec(
    'Key',
    '$_iconHead'
        '<circle data-role="secondary" cx="8.5" cy="12" r="4.5" fill="currentColor" fill-opacity="0.24" stroke="currentColor" stroke-width="1.8"/>'
        '<circle data-role="primary" cx="8.5" cy="12" r="1.4" fill="currentColor"/>'
        '<path data-role="primary" d="M13 12 H21 M18 12 V15 M21 12 V14.5" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/>'
        '</svg>',
  ),
  const IconSpec(
    'Lightning',
    '$_iconHead'
        '<path data-role="primary" d="M13.5 2.5 L5.5 13.2 H11.5 L10.5 21.5 L18.5 10.8 H12.5 Z" fill="currentColor" fill-opacity="0.3" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"/>'
        '</svg>',
  ),
];
