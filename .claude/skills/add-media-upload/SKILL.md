---
name: add-media-upload
description: Let users pick an image (camera or gallery) and upload it with a progress bar and cancel, using `make integrate name=media-upload` (image_picker, ApiClient.upload, AppUploadProgress, CancelSignal), then build the screen flow. Use when asked for photo upload, avatar or profile picture, attachments, camera or gallery picking.
argument-hint: "[upload endpoint, where the upload happens]"
---

# Pick and upload images

## What the installer adds

`make integrate name=media-upload`

| Piece | Where | Role |
|---|---|---|
| `MediaPicker` + `ImagePickerMediaPicker` | `lib/core/media/` | camera or gallery, downscaled and recompressed |
| `uploads` feature | `lib/features/uploads/` | `UploadImageUseCase` (size limit) → `ApiClient.upload` with progress and cancel |
| iOS | `Info.plist` | camera and photo library usage texts |
| Test | `test/features/uploads/...` | URL returned, progress forwarded |

Already in core, without this integration: `LocalFile` (a file or bytes),
`TransferProgress`, `CancelSignal`, `ApiClient.upload` / `sendForm` /
`download`, `AppUploadProgress`, `FileTooLargeFailure`.

Android needs no permission: the system photo picker and the camera intent
work without one.

## Use it in a screen

```dart
// state: uploadStatus (ViewStatus), uploadProgress (TransferProgress),
//        photoUrl, failure
// cubit (injects MediaPicker and UploadImageUseCase)
CancelSignal? _upload;

Future<void> changePhoto(MediaSource source) async {
  final file = await _picker.pickImage(source: source);
  if (file == null) return;                                  // user closed it
  final cancel = _upload = CancelSignal();
  safeEmit(state.copyWith(
    uploadStatus: ViewStatus.loading,
    uploadProgress: TransferProgress.none,
  ));
  final result = await _uploadImage(UploadImageParams(
    file: file,
    onProgress: (progress) =>
        safeEmit(state.copyWith(uploadProgress: progress)),
    cancel: cancel,
  ));
  switch (result) {
    case Ok(:final value):
      safeEmit(state.copyWith(uploadStatus: ViewStatus.success, photoUrl: value));
    case Err(failure: CancelledFailure()):
      safeEmit(state.copyWith(uploadStatus: ViewStatus.initial));  // no error
    case Err(:final failure):
      safeEmit(state.copyWith(uploadStatus: ViewStatus.failure, failure: failure));
  }
}

void cancelUpload() => _upload?.cancel();

@override
Future<void> close() {
  _upload?.cancel();                                         // screen closed
  return super.close();
}
```
The screen shows
`AppUploadProgress(progress: state.uploadProgress, onCancel: cubit.cancelUpload)`
while `uploadStatus.isLoading`, and lets the user choose the source in a
bottom sheet (`<screen>_photo_source_sheet.dart`).

## Steps

1. `make integrate name=media-upload`, `make gen`, `make check`.
2. Backend: set the endpoint, the form field and the response field in
   `uploads_remote_data_source.dart`; delete the TODO.
3. Rewrite the iOS usage texts in `Info.plist` for this app; App Review
   reads them.
4. Build the screen flow above, then test on a device: camera, gallery,
   cancel, a slow network (progress), airplane mode (error).

## Rules

- Check size and type before uploading (`UploadImageUseCase.maxBytes`);
  the server validates again.
- Files: request only what the feature needs; documents need
  `file_picker` (add it the same way).
- Cancel an upload the user abandons with a `CancelSignal` (above); the
  result is `CancelledFailure`, which the cubit does not show.
- Several files or extra fields: `ApiClient.upload(files: {'docs': [a, b]},
  fields: {...})`. A form without files: `ApiClient.sendForm`.
