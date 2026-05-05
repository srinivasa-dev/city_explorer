import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:path_provider/path_provider.dart';

// ── State ──
class PermissionItemState extends Equatable {
  final PermissionStatus cameraStatus;
  final PermissionStatus locationStatus;
  final PermissionStatus photosStatus;
  final String? capturedImagePath;
  final String? locationText;
  final String? savedFilePath;
  final String? fileContent;
  final String? errorMessage;

  const PermissionItemState({
    this.cameraStatus = PermissionStatus.denied,
    this.locationStatus = PermissionStatus.denied,
    this.photosStatus = PermissionStatus.denied,
    this.capturedImagePath,
    this.locationText,
    this.savedFilePath,
    this.fileContent,
    this.errorMessage,
  });

  PermissionItemState copyWith({
    PermissionStatus? cameraStatus,
    PermissionStatus? locationStatus,
    PermissionStatus? photosStatus,
    String? capturedImagePath,
    String? locationText,
    String? savedFilePath,
    String? fileContent,
    String? errorMessage,
  }) {
    return PermissionItemState(
      cameraStatus: cameraStatus ?? this.cameraStatus,
      locationStatus: locationStatus ?? this.locationStatus,
      photosStatus: photosStatus ?? this.photosStatus,
      capturedImagePath: capturedImagePath ?? this.capturedImagePath,
      locationText: locationText ?? this.locationText,
      savedFilePath: savedFilePath ?? this.savedFilePath,
      fileContent: fileContent ?? this.fileContent,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        cameraStatus,
        locationStatus,
        photosStatus,
        capturedImagePath,
        locationText,
        savedFilePath,
        fileContent,
        errorMessage,
      ];
}

// ── Cubit ──
class PermissionsCubit extends Cubit<PermissionItemState> {
  final ImagePicker _imagePicker;

  PermissionsCubit({ImagePicker? imagePicker})
      : _imagePicker = imagePicker ?? ImagePicker(),
        super(const PermissionItemState()) {
    _checkCurrentPermissions();
  }

  /// Checks current permission statuses on init.
  Future<void> _checkCurrentPermissions() async {
    final camera = await Permission.camera.status;
    final location = await Permission.locationWhenInUse.status;
    final photos = await Permission.photos.status;

    emit(state.copyWith(
      cameraStatus: camera,
      locationStatus: location,
      photosStatus: photos,
    ));
  }

  // ── Camera ──

  Future<void> requestCamera() async {
    final status = await Permission.camera.request();
    emit(state.copyWith(cameraStatus: status, errorMessage: null));

    if (status.isPermanentlyDenied) {
      emit(state.copyWith(
        errorMessage: 'Camera permission permanently denied. Open Settings.',
      ));
    }
  }

  Future<void> takePhoto() async {
    if (!state.cameraStatus.isGranted) {
      await requestCamera();
      if (!state.cameraStatus.isGranted) return;
    }

    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (photo != null) {
        emit(state.copyWith(capturedImagePath: photo.path, errorMessage: null));
      }
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to take photo: $e'));
    }
  }

  // ── Location ──

  Future<void> requestLocation() async {
    final status = await Permission.locationWhenInUse.request();
    emit(state.copyWith(locationStatus: status, errorMessage: null));

    if (status.isPermanentlyDenied) {
      emit(state.copyWith(
        errorMessage: 'Location permission permanently denied. Open Settings.',
      ));
    }
  }

  Future<void> getCurrentLocation() async {
    if (!state.locationStatus.isGranted) {
      await requestLocation();
      if (!state.locationStatus.isGranted) return;
    }

    try {
      emit(state.copyWith(locationText: 'Getting location...'));

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      emit(state.copyWith(
        locationText:
            'Lat: ${position.latitude.toStringAsFixed(6)}, Lng: ${position.longitude.toStringAsFixed(6)}',
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        locationText: null,
        errorMessage: 'Failed to get location: $e',
      ));
    }
  }

  // ── Photos ──

  Future<void> requestPhotos() async {
    final status = await Permission.photos.request();
    emit(state.copyWith(photosStatus: status, errorMessage: null));

    if (status.isPermanentlyDenied) {
      emit(state.copyWith(
        errorMessage: 'Photos permission permanently denied. Open Settings.',
      ));
    }
  }

  Future<void> pickFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image != null) {
        emit(state.copyWith(capturedImagePath: image.path, errorMessage: null));
      }
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to pick image: $e'));
    }
  }

  // ── File Storage ──

  Future<void> writeTestFile() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/city_explorer_test.txt');
      final content =
          'City Explorer Test File\nCreated: ${DateTime.now().toIso8601String()}\nThis file was created to test file system access.';

      await file.writeAsString(content);

      emit(state.copyWith(
        savedFilePath: file.path,
        fileContent: content,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to write file: $e'));
    }
  }

  Future<void> readTestFile() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/city_explorer_test.txt');

      if (await file.exists()) {
        final content = await file.readAsString();
        emit(state.copyWith(
          fileContent: content,
          savedFilePath: file.path,
          errorMessage: null,
        ));
      } else {
        emit(state.copyWith(errorMessage: 'Test file not found. Write one first.'));
      }
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to read file: $e'));
    }
  }

  void openSettings() {
    openAppSettings();
  }
}
