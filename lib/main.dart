import 'dart:math';

import 'package:flutter/material.dart';

void main() {
  runApp(const TermoApp());
}

class TermoApp extends StatelessWidget {
  const TermoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Termo Flutter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color.fromARGB(255, 20, 22, 22),
      ),
      home: const TermoHomePage(),
    );
  }
}

class TermoHomePage extends StatefulWidget {
  const TermoHomePage({super.key});

  @override
  State<TermoHomePage> createState() => _TermoHomePageState();
}

class _TermoHomePageState extends State<TermoHomePage>
    with SingleTickerProviderStateMixin {
  // Lista robusta de palavras reais de 5 letras em português (singular e plural)
  final List<String> _palavras = [
    'LIVRO', 'LINDA', // Nota: garantindo que as palavras escolhidas tenham exatamente 5 letras
    'PEDRA', 'PADRE', 'TERRA', 'FESTA', 'FEDER',
    'NOITE', 'NOITE', 'PORTA', 'PROSA', 'CARPA',
    'CARRO', 'COITO', 'PENIS', 'PINTO', 'FEIOS',
    'MUNDO', 'AMIGO', 'AMIGA', 'CANTO', 'CONTA',
    'BEIJO', 'BOIAR', 'MAGIA', 'TINTA', 'SAGAZ',
    'ATLAS', 'FLUXO', 'VETOR', 'PAPEL', 'LIVRE',
    'PODER', 'FORCA', 'IDEIA', 'IDEIA', 'TEXTO',
    'FALAR', 'CORPO', 'VALOR', 'SABER', 'TEMPO',
    'LUISA', 'MARIA', 'PAULO', 'CAIXA', 'PEDRO',
    'IRMAO', 'JOANA', 'BRIGA', 'COMER', 'ASPAS',
    'BARBA', 'BARRA', 'BARLA', 'NAVIO', 'BARCO',
    'BEIRA', 'SONAR', 'JOGOS', 'LICAO', 'VIDEO',
    'FAVOR', 'PESAR', 'MORTE', 'VIVER', 'CARLA',
    'LEGAL', 'RISOS', 'FODER', 'FUDER', 'CRISE',
    'FILME', 'SERIE', 'LIVRO', 'REDES', 'PROVA',
    'TESTE', 'ALUNO', 'LUNAR', 'LIGAR', 'VESGO',
    'RETAS', 'FRETE', 'GARRA', 'ELTON', 'VETAR',
    'VENTO', 'BOLSA', 'NEGRO', 'PENSE', 'PERTO',
    'VANDA', 'ALCIR', 'OSNIR', 'BOLAS', 'PERNA',
    'PROLE', 'ROUPA', 'CANTO', 'LOUSA', 'DUBIO',
  ];

  late String _palavraSecreta;
  final List<List<String>> _guesses = List.generate(
    6,
    (_) => List.filled(5, ''),
  );
  final List<List<LetterStatus>> _statuses = List.generate(
    6,
    (_) => List.filled(5, LetterStatus.initial),
  );

  int _currentRow = 0;
  int _currentCol = 0;
  bool _gameOver = false;

  late AnimationController _shakeController;
  int _shakeRow = -1;

  final Map<String, LetterStatus> _keyStatuses = {};

  @override
  void initState() {
    super.initState();
    _iniciarNovoJogo();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  void _iniciarNovoJogo() {
    final random = Random();
    // Filtra apenas palavras com exatamente 5 letras para garantir a regra
    final palavrasValidas = _palavras.where((p) => p.length == 5).toList();

    setState(() {
      _palavraSecreta = palavrasValidas[random.nextInt(palavrasValidas.length)];
      for (var row in _guesses) {
        row.fillRange(0, 5, '');
      }
      for (var statusRow in _statuses) {
        statusRow.fillRange(0, 5, LetterStatus.initial);
      }
      _currentRow = 0;
      _currentCol = 0;
      _gameOver = false;
      _keyStatuses.clear();
    });
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _onKeyPressed(String valor) {
    if (_gameOver) return;

    setState(() {
      if (valor == 'ENTER') {
        _submeterTentativa();
      } else if (valor == 'BACK') {
        if (_currentCol > 0) {
          _currentCol--;
          _guesses[_currentRow][_currentCol] = '';
        }
      } else {
        if (_currentCol < 5) {
          _guesses[_currentRow][_currentCol] = valor;
          _currentCol++;
        }
      }
    });
  }

  void _submeterTentativa() {
    if (_currentCol < 5) {
      _mostrarMensagem('Letras insuficientes');
      _triggerShake();
      return;
    }

    String tentativa = _guesses[_currentRow].join();

    setState(() {
      List<String> letrasSecretasRestantes = _palavraSecreta.split('');
      List<LetterStatus> linhaStatus = List.filled(5, LetterStatus.absent);

      // 1ª Passada: Encontrar letras corretas (Verde)
      for (int i = 0; i < 5; i++) {
        if (tentativa[i] == _palavraSecreta[i]) {
          linhaStatus[i] = LetterStatus.correct;
          letrasSecretasRestantes[i] = '';
          _keyStatuses[tentativa[i]] = LetterStatus.correct;
        }
      }

      // 2ª Passada: Encontrar letras presentes no lugar errado (Amarelo) ou ausentes (Cinza)
      for (int i = 0; i < 5; i++) {
        if (linhaStatus[i] != LetterStatus.correct) {
          if (letrasSecretasRestantes.contains(tentativa[i])) {
            linhaStatus[i] = LetterStatus.present;
            letrasSecretasRestantes[letrasSecretasRestantes.indexOf(
                  tentativa[i],
                )] =
                '';
            if (_keyStatuses[tentativa[i]] != LetterStatus.correct) {
              _keyStatuses[tentativa[i]] = LetterStatus.present;
            }
          } else {
            if (_keyStatuses[tentativa[i]] == null ||
                _keyStatuses[tentativa[i]] == LetterStatus.initial) {
              _keyStatuses[tentativa[i]] = LetterStatus.absent;
            }
          }
        }
      }

      _statuses[_currentRow] = linhaStatus;

      // Vitória
      if (tentativa == _palavraSecreta) {
        _gameOver = true;
        _exibirDialogoFimDeJogo(true);
        return;
      }

      _currentRow++;
      _currentCol = 0;

      // Derrota por esgotar as tentativas
      if (_currentRow == 6) {
        _gameOver = true;
        _exibirDialogoFimDeJogo(false);
      }
    });
  }

  void _desistirDoJogo() {
    if (_gameOver) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1F),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Desistir da partida?',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Tem certeza que deseja desistir? A palavra secreta será revelada.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCELAR', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _gameOver = true;
              });
              _exibirDialogoFimDeJogo(false, foiDesistencia: true);
            },
            child: const Text(
              'DESISTIR',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _triggerShake() {
    setState(() {
      _shakeRow = _currentRow;
    });
    _shakeController.forward(from: 0).then((_) {
      setState(() {
        _shakeRow = -1;
      });
    });
  }

  void _mostrarMensagem(String msg) {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        duration: const Duration(milliseconds: 1200),
        backgroundColor: Colors.white,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 60, vertical: 90),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _exibirDialogoFimDeJogo(bool venceu, {bool foiDesistencia = false}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1F),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          venceu
              ? '🎉 Fantástico!'
              : (foiDesistencia ? '🏳️ Você Desistiu' : '😢 Não foi dessa vez'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: venceu ? Colors.greenAccent : Colors.orangeAccent,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Text(
              venceu
                  ? 'Você descobriu a palavra secreta em $_currentRow tentativa(s)!'
                  : 'A palavra secreta era:',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            if (!venceu) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF538D4E),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _palavraSecreta,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 4,
                  ),
                ),
              ),
            ],
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF538D4E),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              Navigator.pop(context);
              _iniciarNovoJogo();
            },
            child: const Text(
              'JOGAR NOVAMENTE',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'TERMO',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 6,
            fontSize: 28,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
          onPressed: _iniciarNovoJogo,
          tooltip: 'Novo Jogo',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.flag_rounded, color: Colors.redAccent),
            onPressed: _desistirDoJogo,
            tooltip: 'Desistir',
          ),
        ],
      ),
      body: Column(
        children: [
          const Divider(color: Color(0xFF2A2A2C), height: 1),
          // Tabuleiro centralizado e elegante
          Expanded(
            flex: 6,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 340,
                  maxHeight: 410,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 30,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                        ),
                    itemBuilder: (context, index) {
                      int row = index ~/ 5;
                      int col = index % 5;
                      String letra = _guesses[row][col];
                      LetterStatus status = _statuses[row][col];

                      return AnimatedBuilder(
                        animation: _shakeController,
                        builder: (context, child) {
                          double offset = 0;
                          if (_shakeRow == row) {
                            offset = sin(_shakeController.value * pi * 4) * 6;
                          }
                          return Transform.translate(
                            offset: Offset(offset, 0),
                            child: child,
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: _getCorFundo(status, letra),
                            border: Border.all(
                              color: _getCorBorda(status, letra),
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(6),
                            boxShadow:
                                letra.isNotEmpty &&
                                    status == LetterStatus.initial
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : [],
                          ),
                          child: Center(
                            child: Text(
                              letra,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),

          // Teclado Virtual Moderno
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildKeyboardRow([
                    'Q',
                    'W',
                    'E',
                    'R',
                    'T',
                    'Y',
                    'U',
                    'I',
                    'O',
                    'P',
                  ]),
                  const SizedBox(height: 8),
                  _buildKeyboardRow([
                    'A',
                    'S',
                    'D',
                    'F',
                    'G',
                    'H',
                    'J',
                    'K',
                    'L',
                  ]),
                  const SizedBox(height: 8),
                  _buildKeyboardRow([
                    'ENTER',
                    'Z',
                    'X',
                    'C',
                    'V',
                    'B',
                    'N',
                    'M',
                    'BACK',
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeyboardRow(List<String> letras) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: letras.map((letra) {
        Color corTecla = const Color(0xFF818384);
        if (_keyStatuses.containsKey(letra)) {
          switch (_keyStatuses[letra]!) {
            case LetterStatus.correct:
              corTecla = const Color(0xFF538D4E);
              break;
            case LetterStatus.present:
              corTecla = const Color(0xFFB59F3B);
              break;
            case LetterStatus.absent:
              corTecla = const Color(0xFF3A3A3C);
              break;
            default:
              break;
          }
        }

        return Expanded(
          flex: (letra == 'ENTER' || letra == 'BACK') ? 3 : 2,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            child: Material(
              color: corTecla,
              borderRadius: BorderRadius.circular(6),
              child: InkWell(
                onTap: () => _onKeyPressed(letra),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  height: 52,
                  alignment: Alignment.center,
                  child: letra == 'BACK'
                      ? const Icon(
                          Icons.backspace_outlined,
                          size: 20,
                          color: Colors.white,
                        )
                      : Text(
                          letra,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Color _getCorFundo(LetterStatus status, String letra) {
    if (letra.isEmpty) return const Color(0xFF121213);
    switch (status) {
      case LetterStatus.correct:
        return const Color(0xFF538D4E); // Verde
      case LetterStatus.present:
        return const Color(0xFFB59F3B); // Amarelo
      case LetterStatus.absent:
        return const Color(0xFF3A3A3C); // Cinza escuro
      case LetterStatus.initial:
        return const Color(0xFF121213);
    }
  }

  Color _getCorBorda(LetterStatus status, String letra) {
    if (letra.isEmpty) return const Color(0xFF3A3A3C);
    if (status == LetterStatus.initial) return const Color(0xFF565758);
    return _getCorFundo(status, letra);
  }
}

enum LetterStatus { initial, correct, present, absent }
