import 'package:flutter/material.dart';

// ===== Cores do cardápio =====
const Color corFundo = Color(0xFFD6D6D6); // cinza
const Color corMarrom = Color(0xFF5D4037); // barra lateral e superior
const Color corMarromEscuro = Color(0xFF3E2723);
const Color corAmarelo = Color(0xFFFFC928); // ícones e cards dos pratos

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
  Categoria('Prato Principal', Icons.restaurant, [
    Prato('Feijoada Completa', 'Feijão preto, carnes, arroz, couve, farofa e laranja.', 54.90, Icons.rice_bowl),
    Prato('Picanha na Brasa', 'Picanha grelhada com arroz, feijão tropeiro e vinagrete.', 69.90, Icons.outdoor_grill),
    Prato('Frango Grelhado', 'Filé de frango com legumes salteados e purê de batata.', 39.90, Icons.set_meal),
    Prato('Moqueca de Peixe', 'Peixe no leite de coco e dendê, com arroz e pirão.', 62.90, Icons.soup_kitchen),
    Prato('Lasanha à Bolonhesa', 'Massa fresca, molho bolonhesa, presunto e queijo gratinado.', 44.90, Icons.dinner_dining),
  ]),
  Categoria('Entrada', Icons.tapas, [
    Prato('Bruschetta', 'Pão italiano com tomate, manjericão e azeite.', 24.90, Icons.bakery_dining),
    Prato('Bolinho de Bacalhau', 'Porção com 8 unidades, crocante por fora.', 34.90, Icons.egg_alt),
    Prato('Pastel de Queijo', 'Porção com 6 pastéis de queijo muçarela.', 22.90, Icons.lunch_dining),
    Prato('Salada Caprese', 'Tomate, muçarela de búfala, manjericão e azeite.', 27.90, Icons.eco),
  ]),
  Categoria('Sobremesa', Icons.icecream, [
    Prato('Pudim de Leite', 'Pudim tradicional com calda de caramelo.', 14.90, Icons.cake),
    Prato('Petit Gâteau', 'Bolinho de chocolate com sorvete de creme.', 22.90, Icons.icecream),
    Prato('Brigadeiro Gourmet', 'Porção com 4 brigadeiros de chocolate belga.', 12.90, Icons.cookie),
    Prato('Mousse de Maracujá', 'Mousse leve com calda da fruta.', 13.90, Icons.emoji_food_beverage),
  ]),
  Categoria('Bebidas', Icons.local_drink, [
    Prato('Suco Natural', 'Laranja, limão, abacaxi ou maracujá (500 ml).', 11.90, Icons.local_drink),
    Prato('Refrigerante Lata', 'Coca-Cola, Guaraná ou Sprite (350 ml).', 7.90, Icons.liquor),
    Prato('Água Mineral', 'Com ou sem gás (500 ml).', 5.90, Icons.water_drop),
    Prato('Caipirinha', 'Limão, cachaça, açúcar e gelo.', 19.90, Icons.wine_bar),
    Prato('Café Expresso', 'Café expresso curto ou longo.', 6.90, Icons.coffee),
  ]),
];

String formatarPreco(double valor) =>
    'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';

// ===== Tela =====
class Landing extends StatefulWidget {
  const Landing({super.key});

  @override
  State<Landing> createState() => _LandingState();
}

class _LandingState extends State<Landing> {
  int categoriaSelecionada = 0;

  @override
  Widget build(BuildContext context) {
    final categoria = categorias[categoriaSelecionada];

    return Scaffold(
      backgroundColor: corFundo,
      appBar: AppBar(
        backgroundColor: corMarrom,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.menu_book, color: corAmarelo),
            SizedBox(width: 10),
            Text('Cardápio Digital',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final compacto = constraints.maxWidth < 600;
          return Row(
            children: [
              _barraLateral(compacto),
              Expanded(child: _listaPratos(categoria)),
            ],
          );
        },
      ),
    );
  }

  // Barra lateral marrom com as categorias
  Widget _barraLateral(bool compacto) {
    return Container(
      width: compacto ? 90 : 220,
      color: corMarrom,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 12),
        itemCount: categorias.length,
        itemBuilder: (context, i) {
          final cat = categorias[i];
          final selecionada = i == categoriaSelecionada;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Material(
              color: selecionada ? corMarromEscuro : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => setState(() => categoriaSelecionada = i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 14),
                  child: compacto
                      ? Column(
                          children: [
                            Icon(cat.icone, color: corAmarelo, size: 28),
                            const SizedBox(height: 4),
                            Text(cat.nome,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 11)),
                          ],
                        )
                      : Row(
                          children: [
                            Icon(cat.icone, color: corAmarelo, size: 26),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(cat.nome,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: selecionada
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  )),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Área principal com os pratos da categoria escolhida
  Widget _listaPratos(Categoria categoria) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(categoria.icone, color: corMarrom, size: 30),
              const SizedBox(width: 8),
              Text(categoria.nome,
                  style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: corMarromEscuro)),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 320,
                mainAxisExtent: 230,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: categoria.pratos.length,
              itemBuilder: (context, i) => _cardPrato(categoria.pratos[i]),
            ),
          ),
        ],
      ),
    );
  }

  // Card amarelo de cada prato
  Widget _cardPrato(Prato prato) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: corAmarelo,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
                color: corMarrom, shape: BoxShape.circle),
            child: Icon(prato.icone, color: corAmarelo, size: 30),
          ),
          const SizedBox(height: 12),
          Text(prato.nome,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: corMarromEscuro)),
          const SizedBox(height: 6),
          Expanded(
            child: Text(prato.descricao,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, color: corMarromEscuro)),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                  color: corMarrom, borderRadius: BorderRadius.circular(20)),
              child: Text(formatarPreco(prato.preco),
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
