import 'package:flutter/material.dart';
import 'package:flutter_getx_app/app/modules/home/modules/plan/floor%20plan%20data.dart';

class FloorPlanViewer extends StatelessWidget {
  const FloorPlanViewer({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Taille réelle du widget
        final widgetWidth = constraints.maxWidth;
        final widgetHeight = constraints.maxHeight;
        // Facteurs d’échelle
        final scaleX = widgetWidth / FloorPlanData.svgWidth;
        final scaleY = widgetHeight / FloorPlanData.svgHeight;

        return Stack(
          children: [
            // Image du plan en fond
            Positioned.fill(
              child: Image.asset(
                'assets/plan.png', // Remplace par ton SVG si besoin
                fit: BoxFit.fill,
              ),
            ),
            // Zones interactives
            ...FloorPlanData.zones.map((zone) {
              final scaledRect = Rect.fromLTWH(
                zone.rect.left * scaleX,
                zone.rect.top * scaleY,
                zone.rect.width * scaleX,
                zone.rect.height * scaleY,
              );
              return Positioned(
                left: scaledRect.left,
                top: scaledRect.top,
                width: scaledRect.width,
                height: scaledRect.height,
                child: GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text('Zone sélectionnée : ${zone.label}')),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.2),
                      border: Border.all(color: Colors.green, width: 2),
                    ),
                    child: Center(
                      child: Text(
                        zone.label,
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}
