import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logo_verify/logo_ml_service/logo_ml_service.dart';


class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  bool isLoading = false;
  File? _image;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile =
        await _picker.pickImage(source: source, imageQuality: 80);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }
  final LogoMLService mlService = LogoMLService();
  String result = "";

@override
void initState() {
  super.initState();
  loadModel();
}
Future<void> loadModel() async {
  await mlService.loadModel();
}
 @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return Scaffold(
    backgroundColor: const Color(0xFFF5F7FA),
    appBar: AppBar(
    title: const Text("LogoVerify",
    style: TextStyle(
    fontWeight: FontWeight.bold,
    fontSize: 25,
    color:Color.fromARGB(255, 255, 255, 255)
    ),),

    centerTitle: true,
    flexibleSpace: Container(
    decoration: const BoxDecoration(
    gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
        colors: [
          Colors.blueAccent, 
         Color.fromARGB(255, 3, 1, 104), 
        ],
      ),
    ),
  ),
      ),

  body:Column(
    children: [
    SizedBox(height: MediaQuery.of(context).size.height*0.05),
    Container(
    height: MediaQuery.of(context).size.height * 0.53,
    width: double.infinity,
    decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: Colors.grey.shade300),
    ),
    child: Column(
    children: [
      SizedBox(height: MediaQuery.of(context).size.height * 0.02),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: const Text(
          "Upload or capture a brand logo to verify authenticity",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16),
        ),
      ),

  const SizedBox(height: 12),

  Expanded(
    child: Padding(
    padding: const EdgeInsets.all(12),
    child: Container(
    width: double.infinity,
    decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(16),
    color: Colors.grey.shade100,
            ),
    child: ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: _image == null
    ? const Center(
    child: Icon(Icons.image, size: 80, color: Colors.grey),)
    : Image.file(
    _image!,
    width: double.infinity,
    height: double.infinity,
    fit: BoxFit.contain, // 
                    ),
            ),
          ),
        ),
      ),
    ],
  ),
),
  if (_image != null)
  TextButton.icon(
    onPressed: () {
      setState(() {
        _image = null;
        result = "";
      });
    },
    icon: const Icon(Icons.delete, 
    color:  Color.fromARGB(255, 10, 114, 206) ),
    label: const Text(
      "Remove Image",
      style: TextStyle(
      color:  Color.fromARGB(255, 10, 114, 206)),
    ),
  ),

  const SizedBox(height: 20),

            
  Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
    ElevatedButton.icon(
    onPressed: () => _pickImage(ImageSource.camera),
    icon: const Icon(Icons.camera_alt,color: Colors.white),
    label: const Text("Camera",style: TextStyle(color: Colors.white),),
    style: ElevatedButton.styleFrom(
    backgroundColor: const Color.fromARGB(255, 10, 114, 206),
        ),
      ),
    ElevatedButton.icon(
      onPressed: () => _pickImage(ImageSource.gallery),
      icon: const Icon(Icons.photo,color: Colors.white),
      label: const Text("Gallery",style: TextStyle(color: Colors.white),),
      style: ElevatedButton.styleFrom(
      backgroundColor: const Color.fromARGB(255, 10, 114, 206),
                  ),
                ),
              ],
            ),

  SizedBox(height: MediaQuery.of(context).size.height*0.1,),

            
    SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
      onPressed: () async {
  if (_image == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Please select an image")),
    );
    return;
  }

  setState(() {
    isLoading = true;
  });

  var response = await mlService.verifyLogo(_image!);

  setState(() {
    isLoading = false;
  });

  String status = response["status"] ?? "Unknown";
  double confidence = response["confidence"] ?? 0.0;
  String brand = response["brand"] ?? "Unknown";

  bool isFake = status.toLowerCase() == "fake";

  print("Prediction: $brand | $status | $confidence");

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
    title: const Text("Verification Result"),
    content: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
          Icon(
            isFake ? Icons.warning : Icons.verified,
            color: isFake ? Colors.red : Colors.green,
            size: 60,
          ),

    const SizedBox(height: 15),

          
          Text(
            "Brand: $brand",
             style: const TextStyle(
             fontSize: 18,
             fontWeight: FontWeight.bold,
            ),
          ),

    const SizedBox(height: 8),

          Text(
            isFake ? "Authenticity: Fake" : "Authenticity: Genuine",
            style: TextStyle(
            fontSize: 16,
            color: isFake ? Colors.red : Colors.green,
            fontWeight: FontWeight.w500,
            ),
          ),

          Text(
            "Accuracy: ${(confidence * 100).toStringAsFixed(2)}%",
             style: const TextStyle(fontSize: 16),
          )
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("OK"),
        )
      ],
    ),
  );
},
  style: ElevatedButton.styleFrom(
  backgroundColor: const Color.fromARGB(255, 10, 114, 206),
  shape: RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(12),
      ),
    ),
  child: const Text(
    "Verify Logo",
     style: TextStyle(
      fontSize: 18,
      color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      );
  }
}
