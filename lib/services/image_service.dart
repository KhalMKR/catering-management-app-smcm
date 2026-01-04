import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ImageService {
  final ImagePicker _imagePicker = ImagePicker();
  final logger = Logger();

  // Pick image from gallery or camera
  Future<XFile?> pickImage({required ImageSource source}) async {
    try {
      final pickedFile = await _imagePicker.pickImage(source: source);
      return pickedFile;
    } catch (e) {
      logger.e("Error picking image", error: e);
      return null;
    }
  }

  // Compress image to reduce file size (max ~5MB for 50MB bucket safety)
  Future<File?> compressImage(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();

      // Decode the image
      img.Image? image = img.decodeImage(bytes);
      if (image == null) {
        logger.e("Could not decode image");
        return null;
      }

      // Resize if too large (max 1200px on longest side)
      if (image.width > 1200 || image.height > 1200) {
        image = img.copyResize(
          image,
          width: image.width > image.height ? 1200 : null,
          height: image.height > image.width ? 1200 : null,
          interpolation: img.Interpolation.average,
        );
      }

      // Encode with quality 85 (good balance)
      final compressedBytes = img.encodeJpg(image, quality: 85);

      final compressedFile = File(imageFile.path)
        ..writeAsBytesSync(compressedBytes);

      logger.i(
        "Image compressed: ${bytes.length} → ${compressedBytes.length} bytes",
      );
      return compressedFile;
    } catch (e) {
      logger.e("Error compressing image", error: e);
      return null;
    }
  }

  // Upload image to Supabase storage
  Future<String?> uploadMenuImage({
    required File imageFile,
    required String userId,
  }) async {
    try {
      // Validate userId instead of checking auth session
      logger.i("🔵 [1] Upload userId param: $userId");

      // Log Supabase auth session (anon vs authenticated)
      final session = Supabase.instance.client.auth.currentSession;
      final supaUid = session?.user.id;
      logger.i(
        "🟠 [2] Supabase auth: user=${supaUid ?? 'null'} role=${supaUid != null ? 'authenticated' : 'anon'}",
      );

      // Proceed without session when using public INSERT policies
      if (session == null) {
        logger.w(
          "⚠️ [2a] No Supabase session; proceeding assuming public INSERT policy on bucket 'menu'.",
        );
      }

      if (userId.isEmpty || userId == 'unknown') {
        logger.e("❌ [2] User ID invalid");
        throw Exception("User ID is required for upload");
      }

      // Compress first
      logger.i("🔵 [3] Starting compression...");
      final compressedFile = await compressImage(imageFile);
      if (compressedFile == null) {
        logger.e("❌ [4] Compression failed");
        throw Exception("Failed to compress image");
      }
      logger.i("✅ [5] Compression complete");

      final fileName =
          "menu_items/${userId}/${DateTime.now().millisecondsSinceEpoch}.jpg";

      logger.i("🔵 [6] Uploading to: $fileName");

      await Supabase.instance.client.storage
          .from('menu')
          .upload(
            fileName,
            compressedFile,
            fileOptions: const FileOptions(
              upsert: false,
              contentType: 'image/jpeg',
            ),
          );

      logger.i("✅ [7] File uploaded successfully");

      // Get public URL
      logger.i("🔵 [8] Generating public URL...");
      final publicUrl = Supabase.instance.client.storage
          .from('menu')
          .getPublicUrl(fileName);

      logger.i("✅ [9] Image uploaded: $fileName → $publicUrl");
      return publicUrl;
    } catch (e) {
      logger.e("❌ [ERROR] Upload failed: $e", error: e);
      return null;
    }
  }

  // Delete image from storage
  Future<bool> deleteMenuImage(String imageUrl) async {
    try {
      // Extract path from URL
      final uri = Uri.parse(imageUrl);
      final pathSegments = uri.pathSegments;
      // URL format: /storage/v1/object/public/menu/menu_items/...
      // Extract from "menu_items/..." onwards
      final filePath = pathSegments.skip(5).join('/');

      await Supabase.instance.client.storage.from('menu').remove([filePath]);

      logger.i("Image deleted: $filePath");
      return true;
    } catch (e) {
      logger.e("Error deleting image", error: e);
      return false;
    }
  }
}
