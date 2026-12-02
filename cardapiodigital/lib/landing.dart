import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ===== Cores =====
const Color corFundo = Color(0xFF140D0A); // fundo escuro
const Color corBarra = Color(0xFF241915); // barra superior e lateral
const Color corCard = Color(0xFF2B1E19); // cards dos pratos
const Color corAmarelo = Color(0xFFF2A516); // destaque amarelo/laranja
const Color corTextoSuave = Color(0xFFCFC6C2);

// ===== Modelos =====
class Prato {
  final String id;
  final String nome;
  final String descricao;
  final String imagem;
  final IconData icone; // aparece se a foto não carregar
  final List<String> ingredientes;

  const Prato({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.imagem,
    required this.icone,
    required this.ingredientes,
  });
}

class Categoria {
  final String nome;
  final IconData icone;
  final List<Prato> pratos;

  const Categoria(this.nome, this.icone, this.pratos);
}

String fotoUnsplash(String id) =>
    'https://images.unsplash.com/photo-$id?w=900&q=80&fm=jpg&fit=crop';

// ===== Pratos cadastrados (fixos) =====
final List<Categoria> categorias = [
  Categoria('Entrada', Icons.tapas_outlined, [
    Prato(
      id: 'frios_copinho',
      nome: 'Frios no Copinho',
      descricao:
          'Seleção de frios servida em copinhos individuais, com queijos, '
          'embutidos e azeitonas. Prática e perfeita para abrir a refeição.',
      imagem: fotoUnsplash('1703113690278-35a47db83deb'),
      icone: Icons.tapas,
      ingredientes: [
        'Queijo muçarela em cubos',
        'Presunto',
        'Salame italiano',
        'Peito de peru',
        'Azeitonas verdes',
        'Tomate-cereja',
        'Orégano',
        'Azeite de oliva',
      ],
    ),
  ]),
  Categoria('Prato Principal', Icons.ramen_dining_outlined, [
    Prato(
      id: 'file_madeira',
      nome: 'Filé Mignon ao Molho Madeira',
      descricao:
          'Medalhão de filé mignon ao molho madeira com cogumelos, '
          'acompanhado de arroz branco, purê de batatas cremoso e '
          'salada mista de folhas.',
      imagem: fotoUnsplash('1676300185579-ed2b14891d82'),
      icone: Icons.dinner_dining,
      ingredientes: [
        'Filé mignon',
        'Vinho madeira',
        'Cogumelos champignon',
        'Manteiga e cebola',
        'Arroz branco',
        'Batata',
        'Leite e creme de leite',
        'Mix de folhas verdes',
        'Tomate-cereja',
        'Sal e pimenta a gosto',
      ],
    ),
  ]),
  Categoria('Sobremesa', Icons.icecream_outlined, [
    Prato(
      id: 'verrine_uva',
      nome: 'Verrine de Bombom Aberto de Uva Verde',
      descricao:
          'Camadas de creme de leite condensado, uvas verdes frescas e '
          'ganache de chocolate, servidas em taça individual.',
      imagem: fotoUnsplash('1737099904471-3d32112e00d7'),
      icone: Icons.icecream,
      ingredientes: [
        'Uvas verdes sem semente',
        'Leite condensado',
        'Creme de leite',
        'Chocolate meio amargo',
        'Manteiga',
        'Gemas',
      ],
    ),
    Prato(
      id: 'pave_chocolate',
      nome: 'Pavê de Chocolate',
      descricao:
          'Camadas de biscoito champanhe umedecido, creme branco e creme '
          'de chocolate, finalizado com raspas de chocolate.',
      imagem: fotoUnsplash('1603032305813-be7441bc1037'),
      icone: Icons.cake,
      ingredientes: [
        'Biscoito champanhe',
        'Leite condensado',
        'Leite',
        'Creme de leite',
        'Chocolate em pó',
        'Chocolate meio amargo',
        'Amido de milho',
        'Gemas',
      ],
    ),
  ]),
  Categoria('Bebidas', Icons.local_drink_outlined, [
    Prato(
      id: 'suco',
      nome: 'Suco Natural',
      descricao:
          'Suco feito na hora com frutas frescas. Consulte os sabores do dia.',
      imagem: fotoUnsplash('1600271886742-f049cd451bba'),
      icone: Icons.local_drink,
      ingredientes: [
        'Fruta fresca da estação',
        'Água filtrada',
        'Gelo',
        'Açúcar ou adoçante (opcional)',
      ],
    ),
    Prato(
      id: 'refrigerante',
      nome: 'Refrigerante',
      descricao: 'Refrigerante gelado em lata, servido com gelo e limão.',
      imagem: fotoUnsplash('1544241907-f3f1f5ded15a'),
      icone: Icons.liquor,
      ingredientes: [
        'Refrigerante lata 350 ml',
        'Gelo',
        'Rodela de limão (opcional)',
      ],
    ),
  ]),
];

String formatarDataHora(DateTime d) {
  const dias = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
  const meses = ['Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun',
                 'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'];
  String dois(int n) => n.toString().padLeft(2, '0');
  return '${dias[d.weekday - 1]}, ${dois(d.day)} de ${meses[d.month - 1]}'
      '  •  ${dois(d.hour)}:${dois(d.minute)}';
}

// ===== Tela principal =====
class Landing extends StatefulWidget {
  const Landing({super.key});

  @override
  State<Landing> createState() => _LandingState();
}

class _LandingState extends State<Landing> {
  int selecionado = 0; // 0 = Início, 1.. = categorias
  Prato? pratoAberto; // prato mostrado na tela de detalhes
  final Map<String, int> notas = {}; // avaliações (0 a 5) por prato
  late Timer _relogio;

  @override
  void initState() {
    super.initState();
    _relogio = Timer.periodic(
        const Duration(seconds: 30), (_) => setState(() {}));
    _carregarNotas();
  }

  @override
  void dispose() {
    _relogio.cancel();
    super.dispose();
  }

  // Lê as avaliações salvas no aparelho
  Future<void> _carregarNotas() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lidas = <String, int>{};
      for (final c in categorias) {
        for (final p in c.pratos) {
          final n = prefs.getInt('nota_${p.id}');
          if (n != null) lidas[p.id] = n;
        }
      }
      if (mounted) setState(() => notas.addAll(lidas));
    } catch (_) {
      // Se não conseguir ler, segue sem avaliações salvas.
    }
  }

  Future<void> _avaliar(Prato prato, int nota) async {
    setState(() => notas[prato.id] = nota);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('nota_${prato.id}', nota);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    Widget conteudo;
    if (selecionado == 0) {
      conteudo = const TelaInicio();
    } else if (pratoAberto != null) {
      conteudo = TelaDetalhe(
        prato: pratoAberto!,
        nota: notas[pratoAberto!.id] ?? 0,
        onAvaliar: (n) => _avaliar(pratoAberto!, n),
        onVoltar: () => setState(() => pratoAberto = null),
      );
    } else {
      conteudo = TelaCategoria(
        categoria: categorias[selecionado - 1],
        notas: notas,
        onAbrir: (p) => setState(() => pratoAberto = p),
      );
    }

    return PopScope(
      // O botão "voltar" do Android fecha o detalhe antes de sair do app
      canPop: pratoAberto == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => pratoAberto = null);
      },
      child: Scaffold(
        backgroundColor: corFundo,
        body: SafeArea(
          child: Column(
            children: [
              _barraSuperior(),
              Expanded(
                child: Row(
                  children: [
                    _barraLateral(),
                    Expanded(
                      child: Stack(
                        children: [
                          const Positioned.fill(
                            child: CustomPaint(painter: FundoOndas()),
                          ),
                          Positioned.fill(child: conteudo),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _barraSuperior() {
    return Container(
      height: 56,
      color: corBarra,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Text(
            'senac',
            style: TextStyle(
              color: corAmarelo,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
            ),
          ),
          const Spacer(),
          Text(
            formatarDataHora(DateTime.now()),
            style: const TextStyle(color: corTextoSuave, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _barraLateral() {
    final itens = <(String, IconData)>[
      ('Início', Icons.home_outlined),
      for (final c in categorias) (c.nome, c.icone),
    ];

    return Container(
      width: 84,
      color: corBarra,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: itens.length,
        itemBuilder: (context, i) {
          final (nome, icone) = itens[i];
          final ativo = i == selecionado;
          return InkWell(
            onTap: () => setState(() {
              selecionado = i;
              pratoAberto = null;
            }),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 84,
              color: ativo ? corAmarelo : Colors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icone, color: Colors.white, size: 28),
                  const SizedBox(height: 6),
                  Text(
                    nome,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: ativo ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ===== Tela de boas-vindas =====
class TelaInicio extends StatelessWidget {
  const TelaInicio({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Align(
            alignment: Alignment.topRight,
            child: Text(
              'senac',
              style: TextStyle(
                color: corAmarelo,
                fontSize: 26,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                style: TextStyle(fontSize: 52, fontWeight: FontWeight.w800),
                children: [
                  TextSpan(text: 'Bem', style: TextStyle(color: Colors.white)),
                  TextSpan(
                      text: '-vindo(a)!', style: TextStyle(color: corAmarelo)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text.rich(
            TextSpan(
              style: TextStyle(color: Colors.white, fontSize: 18),
              children: [
                TextSpan(text: 'Que bom ter você aqui no '),
                TextSpan(
                    text: 'Senac',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(width: 120, height: 3, color: corAmarelo),
          const SizedBox(height: 20),
          const Text(
            'Explore o nosso menu e aproveite\numa experiência incrível.',
            style: TextStyle(color: corTextoSuave, fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 36),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 1.5, height: 40, color: corTextoSuave),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 28),
                  child: Text(
                    'Enzo\nDonassan',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: corTextoSuave, fontSize: 14),
                  ),
                ),
                Container(width: 1.5, height: 40, color: corTextoSuave),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ===== Lista de pratos de uma categoria =====
class TelaCategoria extends StatelessWidget {
  final Categoria categoria;
  final Map<String, int> notas;
  final ValueChanged<Prato> onAbrir;

  const TelaCategoria({
    super.key,
    required this.categoria,
    required this.notas,
    required this.onAbrir,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            categoria.nome,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Container(width: 80, height: 3, color: corAmarelo),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.only(bottom: 20),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 340,
                mainAxisExtent: 290,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: categoria.pratos.length,
              itemBuilder: (context, i) {
                final prato = categoria.pratos[i];
                return CardPrato(
                  prato: prato,
                  nota: notas[prato.id] ?? 0,
                  onTap: () => onAbrir(prato),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class CardPrato extends StatelessWidget {
  final Prato prato;
  final int nota;
  final VoidCallback onTap;

  const CardPrato({
    super.key,
    required this.prato,
    required this.nota,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: corCard.withValues(alpha: 0.95),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      elevation: 6,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: corAmarelo.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 160,
                width: double.infinity,
                child: FotoPrato(prato: prato),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                child: Text(
                  prato.nome,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                child: Row(
                  children: [
                    Estrelas(nota: nota, tamanho: 18),
                    const Spacer(),
                    const Text('Ver detalhes',
                        style: TextStyle(color: corAmarelo, fontSize: 12)),
                    const Icon(Icons.chevron_right,
                        color: corAmarelo, size: 18),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===== Tela de detalhes do prato (como a foto base) =====
class TelaDetalhe extends StatelessWidget {
  final Prato prato;
  final int nota;
  final ValueChanged<int> onAvaliar;
  final VoidCallback onVoltar;

  const TelaDetalhe({
    super.key,
    required this.prato,
    required this.nota,
    required this.onAvaliar,
    required this.onVoltar,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final largo = constraints.maxWidth >= 700;

        final foto = ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: FotoPrato(prato: prato),
          ),
        );

        final info = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              prato.nome,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Estrelas(nota: nota, tamanho: 34, onChanged: onAvaliar),
            const SizedBox(height: 4),
            Text(
              nota == 0
                  ? 'Toque nas estrelas para avaliar este prato'
                  : 'Sua avaliação: $nota de 5',
              style: const TextStyle(color: corTextoSuave, fontSize: 12),
            ),
            const SizedBox(height: 16),
            Text(
              prato.descricao,
              style: const TextStyle(
                  color: corTextoSuave, fontSize: 15, height: 1.5),
            ),
            const SizedBox(height: 20),
            Divider(color: Colors.white.withValues(alpha: 0.25)),
            const SizedBox(height: 16),
            const Row(
              children: [
                Icon(Icons.restaurant, color: corAmarelo, size: 22),
                SizedBox(width: 10),
                Text(
                  'Ingredientes',
                  style: TextStyle(
                    color: corAmarelo,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ListaIngredientes(ingredientes: prato.ingredientes),
          ],
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextButton.icon(
                onPressed: onVoltar,
                style: TextButton.styleFrom(foregroundColor: corAmarelo),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Voltar'),
              ),
              const SizedBox(height: 12),
              if (largo)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: foto),
                    const SizedBox(width: 32),
                    Expanded(flex: 6, child: info),
                  ],
                )
              else ...[
                foto,
                const SizedBox(height: 20),
                info,
              ],
            ],
          ),
        );
      },
    );
  }
}

class ListaIngredientes extends StatelessWidget {
  final List<String> ingredientes;

  const ListaIngredientes({super.key, required this.ingredientes});

  Widget _coluna(List<String> itens) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final item in itens)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  ',
                      style: TextStyle(color: Colors.white, fontSize: 15)),
                  Expanded(
                    child: Text(item,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 15)),
                  ),
                ],
              ),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final meio = (ingredientes.length / 2).ceil();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _coluna(ingredientes.sublist(0, meio))),
        const SizedBox(width: 16),
        Expanded(child: _coluna(ingredientes.sublist(meio))),
      ],
    );
  }
}

// ===== Estrelas de avaliação =====
class Estrelas extends StatelessWidget {
  final int nota;
  final double tamanho;
  final ValueChanged<int>? onChanged; // null = só exibe

  const Estrelas({
    super.key,
    required this.nota,
    this.tamanho = 24,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 1; i <= 5; i++)
          GestureDetector(
            onTap: onChanged == null ? null : () => onChanged!(i),
            child: Padding(
              padding: EdgeInsets.only(right: tamanho * 0.12),
              child: Icon(
                i <= nota ? Icons.star_rounded : Icons.star_outline_rounded,
                color: i <= nota ? corAmarelo : Colors.white54,
                size: tamanho,
              ),
            ),
          ),
      ],
    );
  }
}

// ===== Foto do prato (carregada da internet) =====
class FotoPrato extends StatelessWidget {
  final Prato prato;

  const FotoPrato({super.key, required this.prato});

  @override
  Widget build(BuildContext context) {
    final reserva = Container(
      color: corCard,
      alignment: Alignment.center,
      child: Icon(prato.icone, color: corAmarelo, size: 56),
    );

    return Image.network(
      prato.imagem,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progresso) => progresso == null
          ? child
          : Container(
              color: corCard,
              alignment: Alignment.center,
              child: const CircularProgressIndicator(color: corAmarelo),
            ),
      errorBuilder: (context, erro, stack) => reserva,
    );
  }
}

// ===== Ondas laranjas do fundo =====
class FundoOndas extends CustomPainter {
  const FundoOndas();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    final arco = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..color = const Color(0xFF3A2410).withValues(alpha: 0.6);
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.15, h)
        ..quadraticBezierTo(w * 0.55, h * 0.15, w * 1.05, h * 0.25),
      arco,
    );

    final faixa = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF8A5A0B), corAmarelo, Color(0xFFFFB627)],
      ).createShader(rect);
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.25, h)
        ..quadraticBezierTo(w * 0.6, h * 0.55, w, h * 0.6)
        ..lineTo(w, h)
        ..close(),
      faixa,
    );

    canvas.drawPath(
      Path()
        ..moveTo(w * 0.38, h)
        ..quadraticBezierTo(w * 0.68, h * 0.68, w, h * 0.74)
        ..lineTo(w, h)
        ..close(),
      Paint()..color = const Color(0xFF1E130C),
    );

    canvas.drawPath(
      Path()
        ..moveTo(w * 0.55, h)
        ..quadraticBezierTo(w * 0.8, h * 0.8, w, h * 0.82)
        ..lineTo(w, h * 0.9)
        ..quadraticBezierTo(w * 0.85, h * 0.9, w * 0.68, h)
        ..close(),
      faixa,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
