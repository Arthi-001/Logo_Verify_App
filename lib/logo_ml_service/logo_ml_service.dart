import 'dart:io';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class LogoMLService {
  late Interpreter interpreter;

Future loadModel() async {
  interpreter = await Interpreter.fromAsset('assets/model/logo_model_(2).tflite');
  print("MODEL LOADED SUCCESSFULLY");
}

Future<Map<String, dynamic>> verifyLogo(File imageFile) async {
  final image = img.decodeImage(imageFile.readAsBytesSync());

  if (image == null) {
    return {
      "brand": "Unknown",
      "status": "Invalid Image",
      "confidence": 0.0
    };
  }

final resized = img.copyResize(image, width: 224, height: 224);

var input = List.generate(
  1,
    (i) => List.generate(
      224,
      (y) => List.generate(
        224,
        (x) {
          final pixel = resized.getPixel(x, y);
          return [
            pixel.r / 255.0,
            pixel.g / 255.0,
            pixel.b / 255.0
          ];
        },
      ),
    ),
  );

var output = List.filled(7, 0.0).reshape([1, 7]);

interpreter.run(input, output);

 
int maxIndex = 0;
double maxValue = output[0][0];

  for (int i = 1; i < 7; i++) {
    if (output[0][i] > maxValue) {
      maxValue = output[0][i];
      maxIndex = i;
    }
  }

  List<String> labels = [
    "Adidas_Fake",
    "Adidas_Real",
    "Nike_Fake",
    "Nike_Real",
    "Other_Brand",
    "Puma_Fake",
    "Puma_Real"
  ];

String label = labels[maxIndex];
double confidence = maxValue;

  print("Raw Output: $output");
  print("Predicted Label: $label");
  print("Confidence: $confidence");

  
  if (confidence < 0.5) {
    return {
      "brand": "Unknown",
      "status": "Low Confidence",
      "confidence": confidence
    };
  }

 
  if (label == "Other_Brand") {
    return {
      "brand": "Other",
      "status": "Unknown",
      "confidence": confidence
    };
  }

  
List<String> parts = label.split("_");

String brand = parts[0];
String status = parts.length > 1 ? parts[1] : "Unknown";

  return {
    "brand": brand,
    "status": status,
    "confidence": confidence
  };
}
}