import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ===== Cores (tiradas do Figma) =====
const Color corFundo = Color(0xFF0D0705);
const Color corBarra = Color(0xFF281916); // barra lateral
const Color corCard = Color(0xFF241612);
const Color corAmarelo = Color(0xFFD59605); // destaque
const Color corTextoSuave = Color(0xFFD9D2CF);

const String pastaImagens = 'assets/images';

// ===== Modelos =====
class Prato {
  final String id;
  final String nome;
  final String descricao;
  final List<String> imagens; // a primeira é a principal
  final IconData icone; // aparece se a foto não carregar
  final List<String> ingredientes;

  const Prato({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.imagens,
    required this.icone,
    required this.ingredientes,
  });
}

class Categoria {
  final String nome;
  final String iconeImagem;
  final List<Prato> pratos;

  const Categoria(this.nome, this.iconeImagem, this.pratos);
}

// ===== Pratos cadastrados (fixos) =====
const List<Categoria> categorias = [
  Categoria('Entrada', '$pastaImagens/icon_entrada.png', [
    Prato(
      id: 'frios_copinho',
      nome: 'Frios no Copinho',
      descricao:
          'Seleção de frios servida em copinhos individuais, com queijos, '
          'embutidos, azeitonas e uvas. Prática e perfeita para abrir a refeição.',
      imagens: [
        '$pastaImagens/frios.jpg',
        '$pastaImagens/frios_taca.jpg',
      ],
      icone: Icons.tapas,
      ingredientes: [
        'Queijo muçarela em cubos',
        'Presunto',
        'Salame italiano',
        'Peito de peru',
        'Azeitonas verdes',
        'Pepino em conserva',
        'Uvas',
        'Alecrim',
      ],
    ),
  ]),
  Categoria('Prato Principal', '$pastaImagens/icon_principal.png', [
    Prato(
      id: 'file_madeira',
      nome: 'Filé Mignon ao Molho Madeira',
      descricao:
          'Medalhões de filé mignon ao molho madeira com champignon, '
          'acompanhados de arroz branco, purê de batatas cremoso e '
          'salada mista de folhas.',
      imagens: [
        '$pastaImagens/file_madeira.jpg',
        '$pastaImagens/file_pure.jpg',
        '$pastaImagens/salada.jpg',
      ],
      icone: Icons.dinner_dining,
      ingredientes: [
        'Filé mignon',
        'Vinho madeira',
        'Champignon',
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
  Categoria('Sobremesa', '$pastaImagens/icon_sobremesa.png', [
    Prato(
      id: 'verrine_uva',
      nome: 'Verrine de Bombom Aberto de Uva Verde',
      descricao:
          'Camadas de creme branco e creme de chocolate, finalizada com '
          'uvas verdes frescas e lascas de chocolate.',
      imagens: ['$pastaImagens/verrine_uva.jpg'],
      icone: Icons.icecream,
      ingredientes: [
        'Uvas verdes sem semente',
        'Leite condensado',
        'Creme de leite',
        'Chocolate meio amargo',
        'Manteiga',
        'Hortelã',
      ],
    ),
    Prato(
      id: 'pave_chocolate',
      nome: 'Pavê de Chocolate',
      descricao:
          'Creme branco aveludado coberto com ganache e raspas de '
          'chocolate, servido em taça.',
      imagens: ['$pastaImagens/pave.jpg'],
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
  Categoria('Bebidas', '$pastaImagens/icon_bebidas.png', [
    Prato(
      id: 'suco',
      nome: 'Suco Natural',
      descricao:
          'Suco feito na hora com frutas frescas. Consulte os sabores do dia.',
      // Sem foto no Figma: usa uma foto da internet
      imagens: [
        'https://images.unsplash.com/photo-1600271886742-f049cd451bba?w=900&q=80&fm=jpg&fit=crop',
      ],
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
      descricao: 'Refrigerante gelado, servido com gelo.',
      imagens: ['$pastaImagens/refrigerante.jpg'],
      icone: Icons.liquor,
      ingredientes: [
        'Refrigerante lata 350 ml',
        'Gelo',
        'Rodela de limão (opcional)',
      ],
    ),
  ]),
];

// Fotos da Galeria de Preparo (troque pelas fotos dos alunos)
const List<String> fotosPreparo = [
  '$pastaImagens/preparo.jpg',
  '$pastaImagens/preparo.jpg',
  '$pastaImagens/preparo.jpg',
  '$pastaImagens/preparo.jpg',
  '$pastaImagens/preparo.jpg',
  '$pastaImagens/preparo.jpg',
];

String formatarData(DateTime d) {
  const dias = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
  const meses = ['Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun',
                 'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'];
  return '${dias[d.weekday - 1]}, ${d.day.toString().padLeft(2, '0')} '
      'de ${meses[d.month - 1]}';
}

String formatarHora(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

// Logo do Senac em amarelo (o arquivo é branco e é pintado aqui)
class LogoSenac extends StatelessWidget {
  final double largura;
  const LogoSenac({super.key, this.largura = 70});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      '$pastaImagens/logo_senac.png',
      width: largura,
      color: corAmarelo,
      colorBlendMode: BlendMode.srcIn,
    );
  }
}

// ===== Tela principal =====
class Landing extends StatefulWidget {
  const Landing({super.key});

  @override
  State<Landing> createState() => _LandingState();
}

class _LandingState extends State<Landing> {
  // 0 = Início, 1..4 = categorias, 5 = Preparo
  int selecionado = 0;
  Prato? pratoAberto;
  final Map<String, int> notas = {}; // avaliações (0 a 5) por prato
  late Timer _relogio;

  int get indicePreparo => categorias.length + 1;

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
    } catch (_) {}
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
    String fundo = '$pastaImagens/fundo_detalhe.jpg';

    if (selecionado == 0) {
      conteudo = const TelaInicio();
      fundo = '$pastaImagens/fundo_inicio.jpg';
    } else if (selecionado == indicePreparo) {
      conteudo = const TelaPreparo();
    } else if (pratoAberto != null) {
      conteudo = TelaDetalhe(
        key: ValueKey(pratoAberto!.id),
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

    final agora = DateTime.now();

    return PopScope(
      canPop: pratoAberto == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => pratoAberto = null);
      },
      child: Scaffold(
        backgroundColor: corFundo,
        body: SafeArea(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _barraLateral(),
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.asset(fundo, fit: BoxFit.cover),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Data e hora no canto superior direito
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 18, 28, 0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(formatarData(agora),
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 14)),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 10),
                                child: Icon(Icons.circle,
                                    size: 6, color: Colors.white),
                              ),
                              Text(formatarHora(agora),
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 14)),
                            ],
                          ),
                        ),
                        Expanded(child: conteudo),
                      ],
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

  Widget _barraLateral() {
    final itens = <(String, Widget)>[
      ('Início', Image.asset('$pastaImagens/icon_inicio.png', height: 30)),
      for (final c in categorias)
        (c.nome, Image.asset(c.iconeImagem, height: 30)),
      ('Preparo',
          const Icon(Icons.photo_library_outlined,
              color: Colors.white, size: 30)),
    ];

    return Container(
      width: 100,
      color: corBarra,
      child: Column(
        children: [
          const SizedBox(height: 18),
          const LogoSenac(largura: 70),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 4),
              itemCount: itens.length,
              itemBuilder: (context, i) {
                final (nome, icone) = itens[i];
                final ativo = i == selecionado;
                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                  child: Material(
                    color: ativo ? corAmarelo : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => setState(() {
                        selecionado = i;
                        pratoAberto = null;
                      }),
                      child: SizedBox(
                        height: 76,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            icone,
                            const SizedBox(height: 6),
                            Text(
                              nome,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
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
      padding: const EdgeInsets.fromLTRB(40, 8, 28, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Align(
            alignment: Alignment.topRight,
            child: LogoSenac(largura: 120),
          ),
          const SizedBox(height: 28),
          const FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                style: TextStyle(fontSize: 80, fontWeight: FontWeight.w700),
                children: [
                  TextSpan(text: 'Bem', style: TextStyle(color: Colors.white)),
                  TextSpan(
                      text: '-vindo(a)!', style: TextStyle(color: corAmarelo)),
                ],
              ),
            ),
          ),
          const FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                style: TextStyle(color: Colors.white, fontSize: 30),
                children: [
                  TextSpan(text: 'Que bom ter você aqui no '),
                  TextSpan(
                      text: 'Senac',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
          Container(width: 233, height: 4, color: corAmarelo),
          const SizedBox(height: 26),
          const Text(
            'Explore o nosso menu e aproveite\numa experiência incrível.',
            style: TextStyle(
                color: Colors.white, fontSize: 20, fontWeight: FontWeight.w300),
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
      padding: const EdgeInsets.fromLTRB(36, 8, 28, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TituloSecao(titulo: categoria.nome, subtitulo: 'Toque no prato para ver os detalhes'),
          const SizedBox(height: 24),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.only(bottom: 24),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 360,
                mainAxisExtent: 300,
                crossAxisSpacing: 24,
                mainAxisSpacing: 24,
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

// Título com a barrinha amarela vertical (igual à "Galeria de Preparo")
class TituloSecao extends StatelessWidget {
  final String titulo;
  final String subtitulo;

  const TituloSecao({super.key, required this.titulo, required this.subtitulo});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(width: 3, color: corAmarelo),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w600)),
                Text(subtitulo,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w300)),
              ],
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
      color: corCard.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(15),
      clipBehavior: Clip.antiAlias,
      elevation: 6,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 190,
              width: double.infinity,
              child: FotoPrato(caminho: prato.imagens.first, icone: prato.icone),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Text(
                prato.nome,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 12, 12),
              child: Row(
                children: [
                  Estrelas(nota: nota, tamanho: 20),
                  const Spacer(),
                  const Icon(Icons.chevron_right, color: corAmarelo),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===== Tela de detalhes do prato (layout do Figma) =====
class TelaDetalhe extends StatefulWidget {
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
  State<TelaDetalhe> createState() => _TelaDetalheState();
}

class _TelaDetalheState extends State<TelaDetalhe> {
  int fotoAtual = 0;

  @override
  Widget build(BuildContext context) {
    final prato = widget.prato;

    return LayoutBuilder(
      builder: (context, constraints) {
        final largo = constraints.maxWidth >= 700;

        // Foto principal + miniaturas (quando houver mais de uma foto)
        final foto = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: AspectRatio(
                aspectRatio: 386 / 281,
                child: FotoPrato(
                    caminho: prato.imagens[fotoAtual], icone: prato.icone),
              ),
            ),
            if (prato.imagens.length > 1) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  for (int i = 0; i < prato.imagens.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: GestureDetector(
                        onTap: () => setState(() => fotoAtual = i),
                        child: Container(
                          width: 64,
                          height: 46,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: i == fotoAtual
                                  ? corAmarelo
                                  : Colors.white24,
                              width: 2,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: FotoPrato(
                                caminho: prato.imagens[i], icone: prato.icone),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        );

        final info = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              prato.nome,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.w500,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 10),
            Estrelas(nota: widget.nota, tamanho: 38, onChanged: widget.onAvaliar),
            Text(
              widget.nota == 0
                  ? 'Toque nas estrelas para avaliar'
                  : 'Sua avaliação: ${widget.nota} de 5',
              style: const TextStyle(color: corTextoSuave, fontSize: 12),
            ),
            const SizedBox(height: 16),
            Text(
              prato.descricao,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w300,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 6),
            Container(height: 1.5, color: Colors.white54),
          ],
        );

        final ingredientes = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.restaurant, color: corAmarelo, size: 20),
                SizedBox(width: 12),
                Text(
                  'Ingredientes',
                  style: TextStyle(
                    color: corAmarelo,
                    fontSize: 28,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ListaIngredientes(ingredientes: prato.ingredientes),
          ],
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(36, 0, 36, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextButton.icon(
                onPressed: widget.onVoltar,
                style: TextButton.styleFrom(foregroundColor: corAmarelo),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Voltar'),
              ),
              const SizedBox(height: 8),
              if (largo)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 386, child: foto),
                    const SizedBox(width: 32),
                    Expanded(child: info),
                  ],
                )
              else ...[
                foto,
                const SizedBox(height: 20),
                info,
              ],
              const SizedBox(height: 28),
              ingredientes,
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
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•   ',
                      style: TextStyle(color: Colors.white, fontSize: 18)),
                  Flexible(
                    child: Text(item,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w300)),
                  ),
                ],
              ),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final meio = (ingredientes.length / 2).ceil();
    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(child: _coluna(ingredientes.sublist(0, meio))),
          const SizedBox(width: 32),
          Flexible(child: _coluna(ingredientes.sublist(meio))),
        ],
      ),
    );
  }
}

// ===== Galeria de Preparo =====
class TelaPreparo extends StatelessWidget {
  const TelaPreparo({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(36, 8, 28, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TituloSecao(
            titulo: 'Galeria de Preparo',
            subtitulo: 'Confira fotos dos nossos alunos em ação!',
          ),
          const SizedBox(height: 28),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.only(bottom: 24),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 320,
                childAspectRatio: 299 / 190,
                crossAxisSpacing: 24,
                mainAxisSpacing: 16,
              ),
              itemCount: fotosPreparo.length,
              itemBuilder: (context, i) => ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: FotoPrato(
                    caminho: fotosPreparo[i], icone: Icons.photo_outlined),
              ),
            ),
          ),
        ],
      ),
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
              padding: EdgeInsets.only(right: tamanho * 0.08),
              child: Icon(
                Icons.star_rounded,
                color: i <= nota ? const Color(0xFFFFC21A) : const Color(0xFFE6E6E6),
                size: tamanho,
              ),
            ),
          ),
      ],
    );
  }
}

// ===== Foto (do projeto ou da internet) =====
class FotoPrato extends StatelessWidget {
  final String caminho;
  final IconData icone;

  const FotoPrato({super.key, required this.caminho, required this.icone});

  @override
  Widget build(BuildContext context) {
    Widget reserva(BuildContext c, Object e, StackTrace? s) => Container(
          color: corCard,
          alignment: Alignment.center,
          child: Icon(icone, color: corAmarelo, size: 48),
        );

    if (caminho.startsWith('http')) {
      return Image.network(
        caminho,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progresso) => progresso == null
            ? child
            : Container(
                color: corCard,
                alignment: Alignment.center,
                child: const CircularProgressIndicator(color: corAmarelo),
              ),
        errorBuilder: reserva,
      );
    }
    return Image.asset(caminho, fit: BoxFit.cover, errorBuilder: reserva);
  }
}
