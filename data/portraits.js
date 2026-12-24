/* The customers' portraits: for each character id, the engraving (`src`), the
 * crop's centre (`x`, `y`) and `width` as fractions of the scan, and optional
 * `denoise` and `levels`. Edit them in cut-editor.html (Portraits), or here and
 * run python3 tools/portraits/crop.py. */
window.TYPE_HIGH_PORTRAITS = {
  "tobias": {"src": "assets/sources/portraits/tobias.jpg", "x": 0.5, "y": 0.34, "width": 0.62, "sitter": "Fortunius Licetus (1639)", "denoise": 3, "levels": [60, 175]},
  "rowe": {"src": "assets/sources/portraits/rowe.jpg", "x": 0.45, "y": 0.38, "width": 0.5, "sitter": "a woman in a ruff (Hollar, 1640s)"},
  "crane": {"src": "assets/sources/portraits/crane.jpg", "x": 0.5, "y": 0.36, "width": 0.4, "sitter": "John Diodati, minister in Geneva"},
  "thorne": {"src": "assets/sources/portraits/thorne.jpg", "x": 0.52, "y": 0.33, "width": 0.6, "sitter": "Jacobus van Es (Hollar)"},
  "clerk": {"src": "assets/sources/portraits/clerk.jpg", "x": 0.5, "y": 0.375, "width": 0.34, "sitter": "William Fiennes, Viscount Saye and Sele"},
  "kit": {"src": "assets/sources/portraits/kit.jpg", "x": 0.55, "y": 0.45, "width": 0.55, "sitter": "a young man at a window"},
  "sly": {"src": "assets/sources/portraits/sly.jpg", "x": 0.48, "y": 0.38, "width": 0.75, "sitter": "a man with a moustache"},
  "hobbes": {"src": "assets/sources/portraits/hobbes.jpg", "x": 0.5, "y": 0.33, "width": 0.5, "sitter": "Thomas Howard, Earl of Arundel (Hollar)"},
  "pell": {"src": "assets/sources/portraits/pell.jpg", "x": 0.5, "y": 0.32, "width": 0.55, "sitter": "Marcus Gheeraerts the Younger (Hollar)"},
  "hale": {"src": "assets/sources/portraits/hale.jpg", "x": 0.5, "y": 0.3, "width": 0.5, "sitter": "a man with a paper (Hollar)"},
  "brandt": {"src": "assets/sources/portraits/brandt.jpg", "x": 0.635, "y": 0.35, "width": 0.3, "sitter": "Cornelis de Wael, from Lucas and Cornelis de Wael (after Van Dyck)"},
  "gilby": {"src": "assets/sources/portraits/gilby.jpg", "x": 0.54, "y": 0.5, "width": 0.56, "sitter": "Head of an old woman in a cap (17th century); Rijksmuseum RP-P-OB-12.581, public domain (CC0), via Wikimedia Commons"},
  "sparrow": {"src": "assets/sources/portraits/sparrow.jpg", "x": 0.5, "y": 0.32, "width": 0.55, "sitter": "Sir Robert Heath, Chief Justice"},
  "tench": {"src": "assets/sources/portraits/tench.jpg", "x": 0.48, "y": 0.29, "width": 0.52, "sitter": "David Bailly (Coenraet Waumans)"},
  "crouch": {"src": "assets/sources/portraits/crouch.jpg", "x": 0.52, "y": 0.43, "width": 0.45, "sitter": "Thomas Wentworth, Earl of Strafford"},
  "ashby": {"src": "assets/sources/portraits/ashby.jpg", "x": 0.52, "y": 0.33, "width": 0.6, "sitter": "Richard Bernard, pastor of Batcombe (1641)"},
  "harrow": {"src": "assets/sources/portraits/harrow.jpg", "x": 0.45, "y": 0.25, "width": 0.38, "sitter": "Mother Louse, alewife of Louse Hall near Oxford, by David Loggan (c. 1673); British Museum 1848,0911.483, public domain, via Wikimedia Commons"},
  "pye": {"src": "assets/sources/portraits/pye.jpg", "x": 0.55, "y": 0.38, "width": 0.5, "sitter": "Luis de Requesens"},
  "fenner": {"src": "assets/sources/portraits/fenner.jpg", "x": 0.523, "y": 0.335, "width": 0.58, "sitter": "Salomon de Bray"}
};
