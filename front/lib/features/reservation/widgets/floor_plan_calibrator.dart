// ignore_for_file: avoid_web_libraries_in_flutter
import 'dart:ui_web' as ui_web;
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:flutter_getx_app/app/modules/home/modules/plan/floor%20plan%20data.dart';

class FloorPlanCalibrator extends StatefulWidget {
  const FloorPlanCalibrator({super.key});

  @override
  State<FloorPlanCalibrator> createState() => _FloorPlanCalibratorState();
}

class _FloorPlanCalibratorState extends State<FloorPlanCalibrator> {
  late final String _viewId;

  // ✅ FIX 1: Garder les références pour un dispose() propre
  final List<html.Element> _bodyElements = [];

  @override
  void initState() {
    super.initState();
    _viewId = 'calibrator-${DateTime.now().millisecondsSinceEpoch}';
    _register();
  }

  void _register() {
    final container = html.DivElement()
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.position = 'relative'
      ..style.overflow = 'hidden';

    final svgObj = html.ObjectElement()
      ..data = 'assets/plan.svg'
      ..type = 'image/svg+xml'
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.display = 'block'
      ..style.position = 'absolute'
      ..style.top = '0'
      ..style.left = '0';

    final overlay = html.DivElement()
      ..style.position = 'absolute'
      ..style.top = '0'
      ..style.left = '0'
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.cursor = 'crosshair'
      ..style.zIndex = '10';

    final panel = html.DivElement()
      ..style.position = 'fixed'
      ..style.bottom = '80px'
      ..style.left = '260px'
      ..style.background = 'rgba(0,0,0,0.88)'
      ..style.color = '#00FF88'
      ..style.padding = '14px 18px'
      ..style.borderRadius = '10px'
      ..style.fontSize = '13px'
      ..style.fontFamily = 'monospace'
      ..style.zIndex = '9999'
      ..style.maxWidth = '700px'
      ..style.lineHeight = '1.8'
      ..innerHtml = '<b style="color:white">🎯 Outil de calibration</b><br>'
          'Entre un nom puis clique HAUT-GAUCHE puis BAS-DROIT de chaque pièce.<br>'
          '<span style="color:#aaa">Le code Dart sera copié automatiquement.</span>';

    final hint = html.DivElement()
      ..style.position = 'fixed'
      ..style.top = '100px'
      ..style.left = '260px'
      ..style.background = '#22C55E'
      ..style.color = 'white'
      ..style.padding = '7px 14px'
      ..style.borderRadius = '6px'
      ..style.fontSize = '13px'
      ..style.fontWeight = 'bold'
      ..style.zIndex = '9999'
      ..text = '① Entre le nom ci-dessous puis clique HAUT-GAUCHE';

    final nameInput = html.InputElement()
      ..placeholder = 'Nom de la pièce (ex: Salle de Réunion A)'
      ..style.position = 'fixed'
      ..style.top = '140px'
      ..style.left = '260px'
      ..style.padding = '8px 12px'
      ..style.borderRadius = '8px'
      ..style.border = '2px solid #22C55E'
      ..style.fontSize = '13px'
      ..style.width = '340px'
      ..style.zIndex = '9999'
      ..style.background = 'white';

    final resetBtn = html.ButtonElement()
      ..text = '🗑 Effacer tout'
      ..style.position = 'fixed'
      ..style.top = '140px'
      ..style.left = '620px'
      ..style.padding = '8px 14px'
      ..style.borderRadius = '8px'
      ..style.border = 'none'
      ..style.background = '#EF4444'
      ..style.color = 'white'
      ..style.cursor = 'pointer'
      ..style.fontSize = '13px'
      ..style.zIndex = '9999';

    // ✅ FIX 1: Référencer tous les éléments body pour dispose() propre
    html.document.body!
      ..append(hint)
      ..append(nameInput)
      ..append(resetBtn)
      ..append(panel);

    _bodyElements.addAll([hint, nameInput, resetBtn, panel]);

    int clickCount = 0;
    double x1 = 0, y1 = 0;
    String currentLabel = '';
    final List<html.Element> dots = [];
    final List<html.Element> rects = [];
    int zoneIndex = 1;

    overlay.onClick.listen((e) {
      final rect = overlay.getBoundingClientRect();
      final cx = e.client.x - rect.left;
      final cy = e.client.y - rect.top;

      // ✅ FIX 2: SVG viewBox = 2780 × 1974 (récupéré du fichier plan.svg)
      // Ces valeurs doivent correspondre à FloorPlanData.svgWidth/svgHeight
      final svgX = cx / rect.width * FloorPlanData.svgWidth;
      final svgY = cy / rect.height * FloorPlanData.svgHeight;

      final dot = html.DivElement()
        ..style.position = 'absolute'
        ..style.left = '${cx - 5}px'
        ..style.top = '${cy - 5}px'
        ..style.width = '10px'
        ..style.height = '10px'
        ..style.borderRadius = '50%'
        ..style.zIndex = '20';

      if (clickCount == 0) {
        // ✅ FIX 3: nameInput.value est String (pas String?), pas besoin de ?.
        currentLabel = (nameInput.value ?? '').trim();
        if (currentLabel.isEmpty) currentLabel = 'Espace $zoneIndex';
        x1 = svgX;
        y1 = svgY;
        dot.style.background = '#22C55E';
        hint
          ..text = '② Clique maintenant sur le coin BAS-DROIT'
          ..style.background = '#F59E0B';
        panel.innerHtml =
            '<b style="color:white">📍 Point 1</b> x1=${svgX.round()}, y1=${svgY.round()}<br>'
            '<span style="color:#aaa">Clique le coin BAS-DROIT...</span>';
        clickCount = 1;
        overlay.append(dot);
        dots.add(dot);
      } else {
        final left = (x1 < svgX ? x1 : svgX);
        final top = (y1 < svgY ? y1 : svgY);
        final width = (svgX - x1).abs();
        final height = (svgY - y1).abs();

        dot.style.background = '#EF4444';

        // Rectangle visuel orange
        final visRect = html.DivElement()
          ..style.position = 'absolute'
          ..style.left = '${left / FloorPlanData.svgWidth * rect.width}px'
          ..style.top = '${top / FloorPlanData.svgHeight * rect.height}px'
          ..style.width = '${width / FloorPlanData.svgWidth * rect.width}px'
          ..style.height = '${height / FloorPlanData.svgHeight * rect.height}px'
          ..style.border = '2px solid #F59E0B'
          ..style.background = 'rgba(245,158,11,0.18)'
          ..style.zIndex = '15'
          ..style.borderRadius = '3px';

        final lbl = html.DivElement()
          ..style.position = 'absolute'
          ..style.left = '4px'
          ..style.top = '4px'
          ..style.color = 'white'
          ..style.fontSize = '10px'
          ..style.fontWeight = 'bold'
          ..style.background = 'rgba(0,0,0,0.65)'
          ..style.padding = '2px 5px'
          ..style.borderRadius = '3px'
          ..text = currentLabel;
        visRect.append(lbl);
        overlay.append(visRect);
        rects.add(visRect);
        overlay.append(dot);
        dots.add(dot);

        final id = 'space_$zoneIndex';
        final code = "FloorSpaceZone(\n"
            "  spaceId: '$id',\n"
            "  label: '$currentLabel',\n"
            "  rect: Rect.fromLTWH(${left.round()}, ${top.round()}, "
            "${width.round()}, ${height.round()}),\n"
            "),";

        panel.innerHtml = '<b style="color:white">✅ "$currentLabel"</b><br>'
            '<span style="color:#00FF88">$code</span><br><br>'
            '<span style="color:#aaa">📋 Copié dans le presse-papier !</span>';

        // ✅ FIX 4: Gérer l'erreur clipboard proprement
        final clipboardWrite = html.window.navigator.clipboard?.writeText(code);
        clipboardWrite?.catchError((_) {
          panel.innerHtml = '${panel.innerHtml ?? ''}'
              '<br><span style="color:#EF4444">⚠️ Clipboard non disponible, copiez manuellement.</span>';
        });

        // Efface le rectangle et le point rouges après 800ms
        Future.delayed(const Duration(milliseconds: 800), () {
          visRect.remove();
          dot.remove();
        });

        hint
          ..text = '① Entre le nom ci-dessous puis clique HAUT-GAUCHE'
          ..style.background = '#22C55E';
        nameInput.value = '';
        clickCount = 0;
        zoneIndex++;
      }
    });

    resetBtn.onClick.listen((_) {
      for (final d in dots) d.remove();
      for (final r in rects) r.remove();
      dots.clear();
      rects.clear();
      clickCount = 0;
      zoneIndex = 1;
      nameInput.value = '';
      panel.innerHtml =
          '<b style="color:white">🎯 Prêt</b><br>Entre un nom et clique sur une pièce.';
      hint
        ..text = '① Entre le nom ci-dessous puis clique HAUT-GAUCHE'
        ..style.background = '#22C55E';
    });

    container
      ..append(svgObj)
      ..append(overlay);

    ui_web.platformViewRegistry.registerViewFactory(
      _viewId,
      (int id) => container,
    );
  }

  @override
  void dispose() {
    // ✅ FIX 5: Supprimer précisément les éléments qu'on a ajoutés, pas tous les zIndex 9999
    for (final el in _bodyElements) {
      el.remove();
    }
    _bodyElements.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView(viewType: _viewId);
  }
}
