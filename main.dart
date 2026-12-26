import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const SamPuzzleApp());

class SamPuzzleApp extends StatefulWidget {
  const SamPuzzleApp({super.key});
  @override
  State<SamPuzzleApp> createState() => _SamPuzzleAppState();
}

class _SamPuzzleAppState extends State<SamPuzzleApp> {
  ThemeMode mode = ThemeMode.system;
  @override
  void initState() { super.initState(); _loadTheme(); }
  Future<void> _loadTheme() async {
    final p = await SharedPreferences.getInstance();
    final saved = p.getString('app_theme') ?? 'system';
    if (!mounted) return;
    setState(() => mode = saved == 'light' ? ThemeMode.light : saved == 'dark' ? ThemeMode.dark : ThemeMode.system);
  }
  Future<void> _setTheme(ThemeMode value) async {
    setState(() => mode = value);
    final p = await SharedPreferences.getInstance();
    await p.setString('app_theme', value.name);
  }
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SAM PUZZLE INFINIX',
    debugShowCheckedModeBanner: false,
    themeMode: mode,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4), brightness: Brightness.light), useMaterial3: true),
    darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB69CFF), brightness: Brightness.dark), useMaterial3: true),
    home: HomePage(onTheme: _setTheme, themeMode: mode),
  );
}

class HomePage extends StatefulWidget {
  final ValueChanged<ThemeMode> onTheme;
  final ThemeMode themeMode;
  const HomePage({super.key, required this.onTheme, required this.themeMode});
  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  int best = 0;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (mounted) setState(() => best = p.getInt('best_total') ?? 0);
  }
  final games = const [
    ('Puzzle deslizante', 'Ordena los números moviendo las fichas.', Icons.grid_3x3, Colors.deepPurple),
    ('Rompecabezas', 'Intercambia piezas para reconstruir la imagen.', Icons.extension, Colors.teal),
    ('Puzzle de bloques', 'Completa filas y columnas.', Icons.view_module, Colors.orange),
    ('Combina colores', 'Intercambia colores y forma grupos de tres.', Icons.palette, Colors.pink),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(leading: const Padding(padding: EdgeInsets.all(10), child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF7654E8), Color(0xFF13B8A6)]), borderRadius: BorderRadius.all(Radius.circular(12))), child: Icon(Icons.extension_rounded, color: Colors.white))), title: const Text('SAM PUZZLE INFINIX', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: .3)), actions: [
      IconButton(tooltip: 'Configuración', icon: const Icon(Icons.settings_outlined), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsPage(themeMode: widget.themeMode, onTheme: widget.onTheme)))),
      PopupMenuButton<ThemeMode>(tooltip: 'Tema', icon: const Icon(Icons.contrast), onSelected: widget.onTheme, itemBuilder: (_) => const [
        PopupMenuItem(value: ThemeMode.light, child: Text('Claro')),
        PopupMenuItem(value: ThemeMode.dark, child: Text('Oscuro')),
        PopupMenuItem(value: ThemeMode.system, child: Text('Automático')),
      ])
    ]),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF6750A4), Color(0xFF2196A6)]), borderRadius: BorderRadius.circular(24)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('¡Tu próximo desafío empieza aquí!', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('CUATRO JUEGOS  •  RETOS SIN FIN  •  DIVERSIÓN', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 16),
          Row(children: [const Icon(Icons.emoji_events, color: Colors.amber), const SizedBox(width: 8), Text('Mejor puntuación: $best', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600))])
        ])),
      const SizedBox(height: 22),
      const Text('MODOS DE JUEGO', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
      const SizedBox(height: 12),
      ...List.generate(games.length, (i) => Card(
        margin: const EdgeInsets.only(bottom: 12), clipBehavior: Clip.antiAlias,
        child: ListTile(contentPadding: const EdgeInsets.all(14), leading: CircleAvatar(radius: 27, backgroundColor: games[i].$4.withOpacity(.16), child: Icon(games[i].$3, color: games[i].$4, size: 28)),
          title: Text(games[i].$1, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(games[i].$2),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GamePage(index: i, title: games[i].$1))),
        )
      )),
      const SizedBox(height: 8),
      const Center(child: Text('Funciona sin conexión • Progreso guardado en el dispositivo', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)))
    ]),
  );
}


class SettingsPage extends StatelessWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onTheme;
  const SettingsPage({super.key, required this.themeMode, required this.onTheme});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Configuración')), body: ListView(padding: const EdgeInsets.all(18), children: [
    const Text('APARIENCIA', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
    const SizedBox(height: 8),
    Card(child: Column(children: [RadioListTile<ThemeMode>(title: const Text('Claro'), value: ThemeMode.light, groupValue: themeMode, onChanged: (v) { if (v != null) onTheme(v); }), RadioListTile<ThemeMode>(title: const Text('Oscuro'), value: ThemeMode.dark, groupValue: themeMode, onChanged: (v) { if (v != null) onTheme(v); }), RadioListTile<ThemeMode>(title: const Text('Automático'), value: ThemeMode.system, groupValue: themeMode, onChanged: (v) { if (v != null) onTheme(v); })])),
    const SizedBox(height: 18), const Text('ACERCA DE', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
    const Card(child: ListTile(leading: Icon(Icons.extension_rounded), title: Text('SAM PUZZLE INFINIX'), subtitle: Text('Versión 0.2.0 · Cuatro juegos de puzzle'))),
    const Card(child: ListTile(leading: Icon(Icons.phone_android), title: Text('Tus datos permanecen en el dispositivo'), subtitle: Text('El progreso existente se conserva mediante SharedPreferences.'))),
  ]));
}

class _JigsawTilePainter extends CustomPainter {
  final ui.Image image; final int tile; final int grid;
  _JigsawTilePainter(this.image, this.tile, this.grid);
  @override
  void paint(Canvas canvas, Size size) {
    final row = tile ~/ grid, col = tile % grid;
    final srcW = image.width / grid, srcH = image.height / grid;
    final src = Rect.fromLTWH(col * srcW, row * srcH, srcW, srcH);
    final dst = Offset.zero & size;
    canvas.save(); canvas.clipRect(dst);
    canvas.drawImageRect(image, src, dst, Paint()..filterQuality = FilterQuality.medium);
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant _JigsawTilePainter old) => old.image != image || old.tile != tile || old.grid != grid;
}

class GamePage extends StatefulWidget {
  final int index;
  final String title;
  const GamePage({super.key, required this.index, required this.title});
  @override
  State<GamePage> createState() => _GamePageState();
}
class _GamePageState extends State<GamePage> {
  final rng = Random();
  int score = 0, level = 1, moves = 0;
  List<int> slide = [];
  List<int> jigsaw = [];
  List<int> colors = [];
  List<int> blocks = List.filled(64, 0);
  int selected = -1;
  bool busy = false;
  Uint8List? jigsawBytes;
  ui.Image? jigsawImage;
  int jigsawSize = 3;
  int photosUsedToday = 0;
  String quotaDate = '';
  final ImagePicker picker = ImagePicker();

  @override
  void initState() { super.initState(); _load(); _loadPhotoQuota(); _reset(); }
  Future<void> _loadPhotoQuota() async {
    final p = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final savedDay = p.getString('gallery_quota_day') ?? '';
    if (savedDay != today) { await p.setString('gallery_quota_day', today); await p.setInt('gallery_photos_used', 0); }
    if (mounted) setState(() { quotaDate = today; photosUsedToday = savedDay == today ? (p.getInt('gallery_photos_used') ?? 0) : 0; });
  }
  Future<void> _pickJigsawPhoto() async {
    final p = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final savedDay = p.getString('gallery_quota_day') ?? '';
    int used = savedDay == today ? (p.getInt('gallery_photos_used') ?? 0) : 0;
    if (used >= 3) { if (mounted) showDialog(context: context, builder: (_) => AlertDialog(title: const Text('Límite diario alcanzado'), content: const Text('Puedes elegir hasta 3 fotografías nuevas por día en el plan gratuito. Premium ofrecerá fotografías ilimitadas.'), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Entendido'))])); return; }
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 90, maxWidth: 1600);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes); final frame = await codec.getNextFrame();
    await p.setString('gallery_quota_day', today); await p.setInt('gallery_photos_used', used + 1);
    if (!mounted) return;
    setState(() { jigsawBytes = bytes; jigsawImage = frame.image; photosUsedToday = used + 1; quotaDate = today; jigsaw = List.generate(jigsawSize*jigsawSize, (i) => i)..shuffle(rng); selected = -1; });
  }
  void _setJigsawSize(int size) { if (size > 4) { showDialog(context: context, builder: (_) => AlertDialog(title: const Text('Nivel Premium'), content: const Text('Los tableros 5×5 y 6×6 estarán disponibles con SAM PUZZLE PREMIUM.'), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar'))])); return; } setState(() { jigsawSize = size; jigsaw = List.generate(size*size, (i) => i)..shuffle(rng); selected = -1; }); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (mounted) setState(() { score = p.getInt('score_${widget.index}') ?? 0; level = p.getInt('level_${widget.index}') ?? 1; });
  }
  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('score_${widget.index}', score);
    await p.setInt('level_${widget.index}', level);
    final best = p.getInt('best_total') ?? 0;
    if (score > best) await p.setInt('best_total', score);
  }
  void _reset() {
    setState(() {
      moves = 0; selected = -1;
      if (widget.index == 0) {
        slide = List.generate(9, (i) => (i + 1) % 9);
        // Shuffle by legal moves, preserving solvability.
        int blank = 8;
        for (int n = 0; n < 120 + level * 12; n++) {
          final opts = <int>[];
          if (blank % 3 > 0) opts.add(blank - 1);
          if (blank % 3 < 2) opts.add(blank + 1);
          if (blank >= 3) opts.add(blank - 3);
          if (blank < 6) opts.add(blank + 3);
          final next = opts[rng.nextInt(opts.length)];
          slide[blank] = slide[next]; slide[next] = 0; blank = next;
        }
      } else if (widget.index == 1) {
        jigsaw = List.generate(jigsawSize*jigsawSize, (i) => i)..shuffle(rng);
      } else if (widget.index == 2) {
        blocks = List.filled(64, 0);
      } else {
        colors = List.generate(49, (_) => rng.nextInt(5));
      }
    });
  }
  void _gain(int points) {
    setState(() { score += points; moves++; });
    _save();
  }
  void _nextLevel() {
    setState(() => level++);
    _save(); _reset();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('¡Nivel $level desbloqueado!')));
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title), actions: [IconButton(onPressed: _reset, tooltip: 'Reiniciar', icon: const Icon(Icons.refresh))]),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      Row(children: [ _stat('NIVEL', '$level'), const SizedBox(width: 10), _stat('PUNTOS', '$score'), const SizedBox(width: 10), _stat('MOVIMIENTOS', '$moves') ]),
      const SizedBox(height: 22),
      if (widget.index == 0) _sliding(),
      if (widget.index == 1) _jigsaw(),
      if (widget.index == 2) _blockGame(),
      if (widget.index == 3) _colorGame(),
      const SizedBox(height: 20),
      OutlinedButton.icon(onPressed: _reset, icon: const Icon(Icons.restart_alt), label: const Text('Reiniciar partida')),
      const SizedBox(height: 10),
      Text('Récord y progreso guardados en este dispositivo.', textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12))
    ]),
  );
  Widget _stat(String label, String value) => Expanded(child: Container(padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(14)), child: Column(children: [Text(label, style: const TextStyle(fontSize: 9, letterSpacing: .8)), const SizedBox(height: 4), Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17))])));
  Widget _sliding() => Column(children: [
    const Text('Ordena los números del 1 al 8. El espacio vacío queda al final.', textAlign: TextAlign.center),
    const SizedBox(height: 14),
    AspectRatio(aspectRatio: 1, child: GridView.builder(physics: const NeverScrollableScrollPhysics(), itemCount: 9, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 7, mainAxisSpacing: 7), itemBuilder: (_, i) {
      final v = slide[i];
      return InkWell(onTap: () => _moveSlide(i), borderRadius: BorderRadius.circular(16), child: Container(decoration: BoxDecoration(color: v == 0 ? Theme.of(context).colorScheme.surfaceContainerHighest : Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(16)), child: Center(child: Text(v == 0 ? '' : '$v', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onPrimaryContainer)))));
    })),
  ]);
  void _moveSlide(int i) {
    final z = slide.indexOf(0);
    if ((i ~/ 3 - z ~/ 3).abs() + (i % 3 - z % 3).abs() != 1) return;
    setState(() { slide[z] = slide[i]; slide[i] = 0; });
    _gain(5);
    if (List.generate(9, (i) => (i + 1) % 9).toString() == slide.toString()) _nextLevel();
  }
  Widget _jigsaw() => Column(children: [
    const Text('Crea tu rompecabezas con una imagen y ordena todas las piezas.'),
    const SizedBox(height: 12),
    Row(children: [
      Expanded(child: OutlinedButton.icon(onPressed: _pickJigsawPhoto, icon: const Icon(Icons.photo_library_outlined), label: const Text('Elegir foto'))),
      const SizedBox(width: 8),
      PopupMenuButton<int>(onSelected: _setJigsawSize, itemBuilder: (_) => const [PopupMenuItem(value: 3, child: Text('3×3 · Gratis')), PopupMenuItem(value: 4, child: Text('4×4 · Gratis')), PopupMenuItem(value: 5, child: Text('5×5 · Premium')), PopupMenuItem(value: 6, child: Text('6×6 · Premium'))], child: Chip(label: Text('$jigsawSize×$jigsawSize'), avatar: const Icon(Icons.grid_view))),
    ]),
    Align(alignment: Alignment.centerLeft, child: Text('Fotos gratuitas utilizadas hoy: $photosUsedToday/3', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12))),
    const SizedBox(height: 12),
    if (jigsawImage != null) AspectRatio(aspectRatio: 1, child: GridView.builder(physics: const NeverScrollableScrollPhysics(), itemCount: jigsawSize*jigsawSize, gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: jigsawSize, crossAxisSpacing: 3, mainAxisSpacing: 3), itemBuilder: (_, i) => InkWell(onTap: () => _selectJigsaw(i), child: CustomPaint(foregroundPainter: _JigsawTilePainter(jigsawImage!, jigsaw[i], jigsawSize), child: Container(decoration: BoxDecoration(border: Border.all(color: selected == i ? Colors.amber : Colors.white70, width: selected == i ? 4 : 1), borderRadius: BorderRadius.circular(5))))))),
    if (jigsawImage == null) Container(height: 220, alignment: Alignment.center, decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(18)), child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_photo_alternate_outlined, size: 48), SizedBox(height: 8), Text('Elige una foto de tu galería para comenzar')])),
    const SizedBox(height: 8),
    if (jigsawImage != null) Text('Toca dos piezas para intercambiarlas. Completa la imagen para avanzar.', textAlign: TextAlign.center),
  ]);
  void _selectJigsaw(int i) {
    if (selected < 0) { setState(() => selected = i); return; }
    setState(() { final t = jigsaw[i]; jigsaw[i] = jigsaw[selected]; jigsaw[selected] = t; selected = -1; moves++; });
    _gain(10);
    if (jigsaw.toString() == List.generate(jigsawSize*jigsawSize, (i) => i).toString()) _nextLevel();
  }
  Widget _blockGame() => Column(children: [
    const Text('Toca una celda vacía para colocar una pieza. Completa una fila o columna.'),
    const SizedBox(height: 14),
    AspectRatio(aspectRatio: 1, child: GridView.builder(physics: const NeverScrollableScrollPhysics(), itemCount: 64, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 8, crossAxisSpacing: 3, mainAxisSpacing: 3), itemBuilder: (_, i) => InkWell(onTap: () => _placeBlock(i), child: Container(decoration: BoxDecoration(color: blocks[i] == 0 ? Theme.of(context).colorScheme.surfaceContainerHighest : Colors.orange, borderRadius: BorderRadius.circular(5)))))),
    const SizedBox(height: 8), const Text('Versión inicial: coloca bloques individuales; las líneas completas se eliminan.')
  ]);
  void _placeBlock(int i) {
    if (blocks[i] != 0) return;
    setState(() { blocks[i] = 1; });
    int cleared = 0;
    for (int r = 0; r < 8; r++) { if (List.generate(8, (c) => blocks[r*8+c]).every((v) => v == 1)) { for (int c=0;c<8;c++) { blocks[r*8+c]=0; } cleared++; } }
    for (int c = 0; c < 8; c++) { if (List.generate(8, (r) => blocks[r*8+c]).every((v) => v == 1)) { for (int r=0;r<8;r++) { blocks[r*8+c]=0; } cleared++; } }
    _gain(1 + cleared * 20);
    if (cleared > 0 && score > level * 100) _nextLevel();
  }
  Widget _colorGame() => Column(children: [
    const Text('Intercambia dos piezas vecinas para formar líneas de 3 o más colores iguales.'),
    const SizedBox(height: 14),
    AspectRatio(aspectRatio: 1, child: GridView.builder(physics: const NeverScrollableScrollPhysics(), itemCount: 49, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, crossAxisSpacing: 4, mainAxisSpacing: 4), itemBuilder: (_, i) {
      final palette = [Colors.red, Colors.blue, Colors.green, Colors.amber, Colors.purple];
      return InkWell(onTap: () => _selectColor(i), child: Container(decoration: BoxDecoration(color: palette[colors[i]], shape: BoxShape.circle, border: selected == i ? Border.all(color: Theme.of(context).colorScheme.onSurface, width: 3) : null)));
    })),
  ]);
  void _selectColor(int i) {
    if (selected < 0) { setState(() => selected = i); return; }
    final a = selected; final adjacent = (a ~/ 7 - i ~/ 7).abs() + (a % 7 - i % 7).abs() == 1;
    if (!adjacent) { setState(() => selected = i); return; }
    setState(() { final t=colors[a]; colors[a]=colors[i]; colors[i]=t; selected=-1; });
    final matched = <int>{};
    for (int p=0;p<49;p++) {
      final row=p~/7, col=p%7, color=colors[p];
      int left=col; while(left>0 && colors[row*7+left-1]==color) left--;
      int right=col; while(right<6 && colors[row*7+right+1]==color) right++;
      int up=row; while(up>0 && colors[(up-1)*7+col]==color) up--;
      int down=row; while(down<6 && colors[(down+1)*7+col]==color) down++;
      if (right-left+1>=3) for(int c=left;c<=right;c++) matched.add(row*7+c);
      if (down-up+1>=3) for(int r=up;r<=down;r++) matched.add(r*7+col);
    }
    if (matched.isEmpty) { setState(() { final t=colors[a]; colors[a]=colors[i]; colors[i]=t; }); return; }
    setState(() { for(final p in matched) { colors[p]=rng.nextInt(5); } });
    _gain(matched.length * 10);
    if (score >= level * 150) _nextLevel();
  }
}
