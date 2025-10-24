
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// class MyChart extends StatefulWidget {
//   final Map<String, double> data;
//   const MyChart({Key? key, required this.data, required }) : super(key: key);
//   @override
//   State<MyChart> createState() => _MyChartState();
// }

// class _MyChartState extends State<MyChart> {
//   @override
//   Widget build(BuildContext context) {
//     return BarChart(
//       mainBarChart(),
//     );
//   }

//   BarChartGroupData makeGroupData(int x, double y) {
//     return BarChartGroupData(
//       x: x,
//       barRods: [
//         BarChartRodData(
//           toY: y,
//           gradient: LinearGradient(
//               colors: [
//                 Theme.of(context).colorScheme.primary,
//                 Theme.of(context).colorScheme.secondary,
//                 Theme.of(context).colorScheme.tertiary,
//               ],
//               transform: const GradientRotation(pi / 40),
//           ),
//           width: 10,
//           backDrawRodData: BackgroundBarChartRodData(
//             show: true,
//             toY: 5,            
//             color: Colors.grey.shade300
//           )
//         )
//       ]
//     );
//   }

//   List<BarChartGroupData> showingGroups() => List.generate(7, (i) {
//     switch (i) {
//       case 0:
//         return makeGroupData(0, 2);
//       case 1:
//         return makeGroupData(1, 3);
//       case 2:
//         return makeGroupData(2, 2);
//       case 3:
//         return makeGroupData(3, 4.5);
//       case 4:
//         return makeGroupData(4, 3.8);
//       case 5:
//         return makeGroupData(5, 1.5);
//       case 6:
//         return makeGroupData(6, 4);
//       // case 7:
//       //   return makeGroupData(7, 3.8);
//       default: 
//         return throw Error();              
//     }
//   });

//   BarChartData mainBarChart() {
//     return BarChartData(
//       titlesData: FlTitlesData(
//         show: true,
//         rightTitles: const AxisTitles(
//           sideTitles: SideTitles(showTitles: false)
//         ),
//         topTitles: const AxisTitles(
//           sideTitles: SideTitles(showTitles: false)
//         ),
//         bottomTitles: AxisTitles(
//           sideTitles: SideTitles(
//             showTitles: true,
//             reservedSize: 38,
//             getTitlesWidget: getTiles,
//             )
//         ),
//         leftTitles: AxisTitles(
//           sideTitles: SideTitles(
//             showTitles: true,
//             reservedSize: 38,
//             getTitlesWidget: leftTiles
//           )
//         ),
//       ),
//       borderData: FlBorderData(
//         show: false
//       ),
//       gridData: const FlGridData(show: false),
//       barGroups: showingGroups(),
//     );
//   }

//   Widget getTiles(double value, TitleMeta meta) {
//     const style = TextStyle(
//       color: Colors.grey,
//       fontWeight: FontWeight.bold,
//       fontSize: 14,
//     );
//     Widget text;

//     switch (value.toInt()) {
//       case 0:
//         text = const Text('01', style: style);
//         break;
//       case 1:
//         text = const Text('02', style: style);
//         break;
//       case 2:
//         text = const Text('03', style: style);
//         break;
//       case 3:
//         text = const Text('04', style: style);
//         break;
//       case 4:
//         text = const Text('05', style: style);
//         break;
//       case 5:
//         text = const Text('06', style: style);
//         break;
//       case 6:
//         text = const Text('07', style: style);
//         break;
//       case 7:
//         text = const Text('08', style: style);
//         break;
//       default:
//         text = const Text('', style: style);
//         break;            
//     }
//     return SideTitleWidget(
//       axisSide: meta.axisSide, 
//       space: 16,
//       child: text,
//     );
//   }

//   Widget leftTiles(double value, TitleMeta meta) {
//     const style = TextStyle(
//       color: Colors.grey,
//       fontWeight: FontWeight.bold,
//       fontSize: 14,
//     );
//     String text;
//     if (value == 0) {
//       text = '1K';
//     } else if (value == 2) {
//       text = '2K';
//     } else if (value == 3) {
//       text = '3K';
//     } else if (value == 4) {
//       text = '4K';
//     } else if (value == 5) {
//       text = '5K';
//     } else {
//       return Container();
//     }
//     return SideTitleWidget(
//       axisSide: meta.axisSide, 
//       space: 0,
//       child: Text(text, style: style),
//   );
//   }
// }




import 'dart:math' as math;

class BarChartScreen extends StatefulWidget {
  final Map<String, double> dailyData;
  final Map<String, double> categoryData;
  final String monthLabel;

  const BarChartScreen({
    super.key,
    required this.dailyData,
    required this.categoryData,
    required this.monthLabel,
  });

  @override
  _BarChartScreenState createState() => _BarChartScreenState();
}

class _BarChartScreenState extends State<BarChartScreen> {
  int? touchedIndex;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Charts for ${widget.monthLabel}'),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Total Daily Expenses',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 25),
              _buildBarChart(context),
              const SizedBox(height: 25),
              const Text(
                'Category Breakdown',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              _buildPieChart(context),
              const SizedBox(height: 10),
              const Align(
                alignment: Alignment.center,
                child: Text(
                  'Touch for more information',
                  style: TextStyle(
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                    color: Colors.grey,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBarChart(BuildContext context) {
    double calculatedWidth = widget.dailyData.length * 60.0;
    double minWidth = 300.0; // Minimum width
    double maxWidth = MediaQuery.of(context).size.width * 2; // Maximum width (example: 2 times the screen width)

    return Container(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              SizedBox(
                width: math.max(minWidth, math.min(calculatedWidth, maxWidth)),
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: widget.dailyData.values.reduce((a, b) => a > b ? a : b) + 7,
                    gridData: const FlGridData(
                      show: false,
                    ),
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        tooltipPadding: const EdgeInsets.all(8),
                        tooltipMargin: 8,
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          return BarTooltipItem(
                            '${widget.dailyData.keys.elementAt(group.x.toInt())}\n',
                            const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                            children: <TextSpan>[
                              TextSpan(
                                text: 'RM ${rod.toY.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: Colors.yellow,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    titlesData: FlTitlesData(
                      show: true,
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final date = DateFormat('yyyy-MM-dd').parse(widget.dailyData.keys.elementAt(value.toInt()));
                            final day = DateFormat('dd-MM').format(date);
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                day,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            );
                          },
                          reservedSize: 28,
                        ),
                      ),
                    ),
                    borderData: FlBorderData(
                      show: true,
                      border: const Border(
                        bottom: BorderSide(color: Colors.grey, width: 1),
                      ),
                    ),
                    barGroups: widget.dailyData.entries.map((entry) {
                      int index = widget.dailyData.keys.toList().indexOf(entry.key);
                      return BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: entry.value,
                            gradient: const LinearGradient(
                              colors: [Colors.blue, Colors.lightBlueAccent],
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                            ),
                            width: 30, // Increase the width of the bars
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(10),
                              topRight: Radius.circular(10),
                            ), // Add circular shape only to the top of the bars
                            backDrawRodData: BackgroundBarChartRodData(
                              show: true,
                              toY: widget.dailyData.values.reduce((a, b) => a > b ? a : b) + 7,
                              color: Colors.grey[200]!,
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPieChart(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: PieChart(
          PieChartData(
            pieTouchData: PieTouchData(
              touchCallback: (FlTouchEvent event, pieTouchResponse) {
                setState(() {
                  if (pieTouchResponse == null || pieTouchResponse.touchedSection == null) {
                    touchedIndex = -1;
                    return;
                  }
                  touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                });
              },
            ),
            sections: _buildPieChartSections(),
            centerSpaceRadius: 40,
            sectionsSpace: 2,
            borderData: FlBorderData(show: false),
          ),
        ),
      ),
    );
  }

  List<PieChartSectionData> _buildPieChartSections() {
    final double total = widget.categoryData.values.reduce((a, b) => a + b);
    return widget.categoryData.entries.map((entry) {
      final double value = entry.value;
      final double percentage = (value / total) * 100;
      final bool isTouched = widget.categoryData.keys.toList().indexOf(entry.key) == touchedIndex;
      final double fontSize = isTouched ? 18 : 14;
      final double radius = isTouched ? 110 : 100;
      return PieChartSectionData(
        color: Colors.primaries[widget.categoryData.keys.toList().indexOf(entry.key) % Colors.primaries.length],
        value: value,
        title: isTouched ? '${entry.key}\n RM ${value.toStringAsFixed(2)}' : '${percentage.toStringAsFixed(1)}%',
        radius: radius,
        titleStyle: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: const Color.fromARGB(255, 255, 255, 255),
        ),
      );
    }).toList();
  }
}