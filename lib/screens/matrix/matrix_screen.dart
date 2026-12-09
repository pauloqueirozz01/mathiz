import 'package:flutter/material.dart';

import 'package:mathiz/core/constants/app_spacing.dart';

import 'package:mathiz/models/history_activity.dart';

import 'package:mathiz/screens/matrix/widgets/matrix_grid_widget.dart';
import 'package:mathiz/services/matrix_service.dart';
import 'package:mathiz/services/history_service.dart';

import "package:mathiz/widgets/app_bottom_navigation.dart";

import "package:mathiz/screens/matrix/widgets/matrix_input_card.dart";
import "package:mathiz/screens/matrix/widgets/matrix_result_card.dart";
import "package:mathiz/screens/matrix/widgets/matrix_dimension_card.dart";
import "package:mathiz/screens/matrix/widgets/matrix_actions_card.dart";
import "package:mathiz/screens/matrix/widgets/matrix_header_section.dart";

class MatrixScreen extends StatefulWidget {
  const MatrixScreen({super.key});

  @override
  State<MatrixScreen> createState() => _MatrixScreenState();
}

class _MatrixScreenState extends State<MatrixScreen> {
  /// Quantidade de linhas
  int rows = 3;

  /// Quantidade de colunas
  int cols = 3;

  /// Matrizes de entrada
  List<List<double>> matrixA = [];
  List<List<double>> matrixB = [];

  /// Resultado da operação
  List<List<double>> resultMatrix = [];

  /// Operação selecionada
  String selectedOperation = "";

  @override
  void initState() {
    super.initState();

    /// Gera uma matriz 3x3 ao abrir a tela
    generateMatrices();
  }

  /// Cria novamente as matrizes com o tamanho atual
  void generateMatrices() {
    setState(() {
      matrixA = List.generate(rows, (_) => List.filled(cols, 0));
      matrixB = List.generate(rows, (_) => List.filled(cols, 0));

      resultMatrix = [];
    });
  }

  /// Executa o cálculo escolhido
  Future<void> calculateResult() async {
    if (selectedOperation.isEmpty) {
      return;
    }

    // Validando Soma e Subtração
    if ((selectedOperation == "Soma" || selectedOperation == "Subtração") &&
        !MatrixService.canAddOrSubtract(matrixA, matrixB)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("As matrizes precisam ter o mesmo tamanho"),
        ),
      );

      return;
    }

    // Validando Multiplicação
    if (selectedOperation == "Multiplicação" &&
        !MatrixService.canMultiply(matrixA, matrixB)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Número de colunas de A deve ser igual ao número de linhas de B",
          ),
        ),
      );

      return;
    }

    String activityType = "";
    String activityTitle = "";

    if (selectedOperation == "Multiplicação" && rows != cols) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "No MVP a multiplicação suporta apenas matrizes quadradas.",
          ),
        ),
      );

      return;
    }

    setState(() {
      switch (selectedOperation) {
        case "Soma":
          resultMatrix = MatrixService.sum(matrixA, matrixB);

          activityType = "matrix_sum";
          activityTitle = "Soma de Matrizes";
          break;

        case "Subtração":
          resultMatrix = MatrixService.subtract(matrixA, matrixB);

          activityType = "matrix_subtract";
          activityTitle = "Subtração de Matrizes";
          break;

        case "Multiplicação":
          resultMatrix = MatrixService.multiply(matrixA, matrixB);

          activityType = "matrix_multiply";
          activityTitle = "Multiplicação de Matrizes";
          break;
      }
    });

    await HistoryService.save(
      HistoryActivity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),

        type: activityType,

        category: "matrix",

        title: activityTitle,

        description: "${matrixA.length}x${matrixA[0].length}",

        result: resultMatrix.toString(),

        createdAt: DateTime.now(),

        metadata: {
          "matrixA": matrixA,
          "matrixB": matrixB,
          "resultMatrix": resultMatrix,
        },
      ),
    );
  }

  /// Limpa todos os valores das matrizes
  void clearMatrices() {
    setState(() {
      matrixA = List.generate(rows, (_) => List.filled(cols, 0));

      matrixB = List.generate(rows, (_) => List.filled(cols, 0));

      resultMatrix = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 1),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              const SizedBox(height: AppSpacing.xl),

              const MatrixHeaderSection(),

              const SizedBox(height: AppSpacing.xl),

              MatrixDimensionCard(
                rows: rows,
                cols: cols,

                onRowsChanged: (value) {
                  setState(() => rows = value);
                },

                onColsChanged: (value) {
                  setState(() => cols = value);
                },

                onGenerate: generateMatrices,
              ),

              const SizedBox(height: AppSpacing.lg),

              MatrixInputCard(
                title: "Matriz A",

                child: MatrixGridWidget(
                  matrix: matrixA,

                  onValueChanged: (row, col, value) {
                    setState(() {
                      matrixA[row][col] = value;
                    });
                  },
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              MatrixInputCard(
                title: "Matriz B",

                child: MatrixGridWidget(
                  matrix: matrixB,

                  onValueChanged: (row, col, value) {
                    setState(() {
                      matrixB[row][col] = value;
                    });
                  },
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              MatrixActionsCard(
                selectedOperation: selectedOperation,

                onOperationChanged: (value) {
                  setState(() {
                    selectedOperation = value;
                  });
                },

                onCalculate: calculateResult,
              ),

              const SizedBox(height: AppSpacing.lg),

              MatrixResultCard(
                matrix: resultMatrix,
                operation: selectedOperation,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
