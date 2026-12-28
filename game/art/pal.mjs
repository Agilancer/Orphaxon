// The master ramps. Every picture in the game is painted from these and nothing else. Dark to light; shadows turn to
// plum and night blue, lights to warm gold or cold teal.
import { ramp, C } from './px.mjs';
export const INK = C('#0b0814');
export const P = {
  // him
  violet: ramp('#170b2e', '#2c1456', '#4a2088', '#6d30b8', '#9650e0', '#c287f6', '#f0d8ff'),
  gold: ramp('#2a130f', '#5c2d12', '#96551a', '#d08a28', '#f4bf4a', '#ffe894', '#fffce6'),
  suit: ramp('#0c0b18', '#181830', '#292b48', '#40456a', '#626b94', '#94a2c4'),
  visor: ramp('#04222e', '#0a5264', '#12909a', '#38d4c8', '#a4fbe4', '#f4fff8'),
  // the heir
  chitin: ramp('#1c0f1c', '#3d2430', '#6b4848', '#9c7864', '#cbb08a', '#efe0ba', '#fffdf0'),
  sinew: ramp('#160614', '#3a0c24', '#681630', '#9c2a3a', '#cf5048', '#f49070'),
  blood: ramp('#220410', '#560a1c', '#981428', '#e02c34', '#ff6e4c', '#ffc890', '#fff6e0'),
  // beasts
  shell: ramp('#0a1220', '#12283a', '#1c4654', '#2e6c70', '#52988c', '#92c8ac', '#dcf4d0'),
  acid: ramp('#0c1f10', '#1a4a18', '#36861c', '#74c828', '#c2f25a', '#f6ffc8'),
  moth: ramp('#120a2a', '#261650', '#40307e', '#5c58ac', '#7c90d4', '#aed0f0', '#ecfbff'),
  lure: ramp('#2a0826', '#6a1456', '#b82a84', '#f45cae', '#ffa8d4', '#fff0f8'),
  hide: ramp('#160e14', '#2c1c20', '#48302e', '#6a4a3c', '#906c50', '#b8946c', '#dcc49a'),
  iron: ramp('#0c0e18', '#1a2030', '#2e384a', '#4a586a', '#70828e', '#a4b6b8', '#e2ece4'),
  ember: ramp('#26060a', '#661010', '#b02c10', '#ee6414', '#ffa630', '#ffe070', '#fffbdc'),
  mantis: ramp('#0e0c1e', '#1e1c3c', '#30345c', '#46567e', '#64809e', '#98b8c0', '#dcf0e4'),
  blade: ramp('#1a2030', '#3a4a5e', '#6c8494', '#a8c2c4', '#dcf0e6', '#ffffff'),
  // places
  slate: ramp('#0a0a16', '#121426', '#1c2138', '#2a324c', '#3e4a64', '#5a6a80', '#7e92a0', '#aec0c0'),
  rust: ramp('#140a10', '#2a1418', '#482218', '#6e361e', '#985428', '#c27c40', '#e4ac6c'),
  deep: ramp('#050a14', '#081522', '#0e2432', '#163844', '#245058', '#387070', '#5a9688', '#94c4a8'),
  moss: ramp('#08140e', '#102a18', '#1c4622', '#30682a', '#549038', '#8cba52', '#ccde88'),
  glow: ramp('#062430', '#0a4c5c', '#108890', '#30ccbc', '#90f6d8', '#f0fff4'),
  fung: ramp('#160a1a', '#34142c', '#5a2440', '#86445a', '#b27c7c', '#dcbcaa'),
  basalt: ramp('#0c070c', '#180e14', '#28181c', '#3c2628', '#563a36', '#765448', '#9a7660', '#c09c80'),
  bone: ramp('#120c18', '#221a2a', '#382e3e', '#544856', '#786a70', '#a0928c', '#c8bca8', '#ece4cc'),
  dusk: ramp('#0a0a1c', '#12122e', '#1e1c46', '#302a60', '#4c3c78', '#74548a', '#a87494', '#dca094', '#f8d0a0'),
  // the seven areas that came later
  hull: ramp('#08100f', '#12201e', '#203431', '#344c46', '#52705f', '#7f9c86', '#b8ccb4'),
  frost: ramp('#0a1020', '#14223a', '#223c58', '#3c6078', '#6c94a2', '#aacad0', '#e6f6f4'),
  water: ramp('#030c12', '#06202a', '#0b3a44', '#17595c', '#347f78', '#6fae9c', '#b8dcc4'),
  tallow: ramp('#140d08', '#2c1f12', '#4a3820', '#705a34', '#9c8450', '#c8b480', '#ece0b8'),
  glare: ramp('#2a3036', '#56626a', '#8a9a9c', '#b8c8c2', '#dce8dc', '#f4faec', '#ffffff'),
  thread: ramp('#1a0a14', '#381826', '#623040', '#925060', '#bf8086', '#e2b6b0', '#fae8dc'),
  pith: ramp('#3a3448', '#6a6278', '#9a92a6', '#c4bcc8', '#e2dce2', '#f6f2f2', '#ffffff'),
};
export const LIGHT = (() => { const v = [0.42, -0.7, 0.58], l = Math.hypot(...v); return v.map((a) => a / l); })();
// which ramp a colour belongs to, and one step up or down it
const OF = new Map(); for (const R of Object.values(P)) R.forEach((c, i) => { if (!OF.has(c)) OF.set(c, { R, i }); });
export const shift = (c, d) => { const o = OF.get(c); return o ? o.R[Math.max(0, Math.min(o.R.length - 1, o.i + d))] : c; };
export const rampOf = (c) => OF.get(c);
