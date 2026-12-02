import 'dart:async';

import 'package:flutter/material.dart';

// ===== Cores =====
const Color corFundo = Color(0xFF140D0A); // fundo escuro
const Color corBarra = Color(0xFF241915); // barra superior e lateral
const Color corCard = Color(0xFF2B1E19); // cards dos pratos
const Color corAmarelo = Color(0xFFF2A516); // destaque amarelo/laranja
const Color corTextoSuave = Color(0xFFCFC6C2);

// ===== Modelos =====
class Prato {
  final String nome;
  final String descricao;
  final double preco;
  final IconData icone;

  const Prato(this.nome, this.descricao, this.preco, this.icone);
}

class Categoria {
  final String nome;
  final IconData icone;
  final List<Prato> pratos;

  const Categoria(this.nome, this.icone, this.pratos);
}

// ===== Pratos cadastrados (fixos) =====
const List<Categoria> categorias = [
  Categoria('Entrada', Icons.tapas_outlined, [
    Prato('Bruschetta', 'Pão italiano com tomate, manjericão e azeite.', 24.90, Icons.bakery_dining),
    Prato('Bolinho de Bacalhau', 'Porção com 8 unidades, crocante por fora.', 34.90, Icons.egg_alt),
    Prato('Pastel de Queijo', 'Porção com 6 pastéis de queijo muçarela.', 22.90, Icons.lunch_dining),
    Prato('Salada Caprese', 'Tomate, muçarela de búfala, manjericão e azeite.', 27.90, Icons.eco),
  ]),
  Categoria('Prato Principal', Icons.ramen_dining_outlined, [
    Prato('Feijoada Completa', 'Feijão preto, carnes, arroz, couve, farofa e laranja.', 54.90, Icons.rice_bowl),
    Prato('Picanha na Brasa', 'Picanha grelhada com arroz, feijão tropeiro e vinagrete.', 69.90, Icons.outdoor_grill),
    Prato('Frango Grelhado', 'Filé de frango com legumes salteados e purê de batata.', 39.90, Icons.set_meal),
    Prato('Moqueca de Peixe', 'Peixe no leite de coco e dendê, com arroz e pirão.', 62.90, Icons.soup_kitchen),
    Prato('Lasanha à Bolonhesa', 'Massa fresca, molho bolonhesa, presunto e queijo gratinado.', 44.90, Icons.dinner_dining),
  ]),
  Categoria('Sobremesa', Icons.icecream_outlined, [
    Prato('Pudim de Leite', 'Pudim tradicional com calda de caramelo.', 14.90, Icons.cake),
    Prato('Petit Gâteau', 'Bolinho de chocolate com sorvete de creme.', 22.90, Icons.icecream),
    Prato('Brigadeiro Gourmet', 'Porção com 4 brigadeiros de chocolate belga.', 12.90, Icons.cookie),
    Prato('Mousse de Maracujá', 'Mousse leve com calda da fruta.', 13.90, Icons.emoji_food_beverage),
  ]),
  Categoria('Bebidas', Icons.local_drink_outlined, [
    Prato('Suco Natural', 'Laranja, limão, abacaxi ou maracujá (500 ml).', 11.90, Icons.local_drink),
    Prato('Refrigerante Lata', 'Coca-Cola, Guaraná ou Sprite (350 ml).', 7.90, Icons.liquor),
    Prato('Água Mineral', 'Com ou sem gás (500 ml).', 5.90, Icons.water_drop),
    Prato('Caipirinha', 'Limão, cachaça, açúcar e gelo.', 19.90, Icons.wine_bar),
    Prato('Café Expresso', 'Café expresso curto ou longo.', 6.90, Icons.coffee),
  ]),
];

String formatarPreco(double valor) =>
    'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';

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
  // 0 = Início, 1.. = categorias
  int selecionado = 0;
  late Timer _relogio;

  @override
  void initState() {
    super.initState();
    _relogio = Timer.periodic(
        const Duration(seconds: 30), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _relogio.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                        selecionado == 0
                            ? const TelaInicio()
                            : TelaCategoria(
                                categoria: categorias[selecionado - 1]),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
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
            onTap: () => setState(() => selecionado = i),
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

// ===== Tela de uma categoria =====
class TelaCategoria extends StatelessWidget {
  final Categoria categoria;

  const TelaCategoria({super.key, required this.categoria});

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
                maxCrossAxisExtent: 320,
                mainAxisExtent: 210,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: categoria.pratos.length,
              itemBuilder: (context, i) => CardPrato(prato: categoria.pratos[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class CardPrato extends StatelessWidget {
  final Prato prato;

  const CardPrato({super.key, required this.prato});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: corCard.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: corAmarelo.withValues(alpha: 0.35)),
        boxShadow: const [
          BoxShadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: corAmarelo,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(prato.icone, color: corFundo, size: 28),
          ),
          const SizedBox(height: 12),
          Text(
            prato.nome,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Text(
              prato.descricao,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: corTextoSuave, fontSize: 13),
            ),
          ),
          Text(
            formatarPreco(prato.preco),
            style: const TextStyle(
              color: corAmarelo,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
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

    // Arco fino e escuro no alto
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

    // Faixa larga laranja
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

    // Recorte escuro por cima, formando a "onda"
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.38, h)
        ..quadraticBezierTo(w * 0.68, h * 0.68, w, h * 0.74)
        ..lineTo(w, h)
        ..close(),
      Paint()..color = const Color(0xFF1E130C),
    );

    // Segunda faixa laranja mais fina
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
