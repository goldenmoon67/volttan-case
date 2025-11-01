# Flutter Integration Guide

## API Endpoints

### Base URL
- Local: `http://localhost:8000`
- Production: `https://your-backend.onrender.com`

## 1. Create Job (Image Editing)

**Endpoint:** `POST /api/jobs`

**Request:**
```dart
final formData = FormData.fromMap({
  'image': await MultipartFile.fromFile(
    imageFile.path,
    filename: 'image.jpg',
  ),
  'prompt': 'add a hat to my head',
});

final response = await dio.post(
  'http://localhost:8000/api/jobs',
  data: formData,
);

// Response (201)
{
  "id": "uuid",
  "status": "pending",
  "prompt": "add a hat to my head",
  "original_image_path": "uploads/uuid.jpg",
  "result_image_url": null,
  "created_at": "2025-10-30T20:22:52"
}
```

## 2. Get Job Status

**Endpoint:** `GET /api/jobs/{job_id}`

**Request:**
```dart
final response = await dio.get(
  'http://localhost:8000/api/jobs/$jobId',
);

// Response (200)
{
  "id": "uuid",
  "status": "completed",  // pending → processing → completed
  "prompt": "add a hat to my head",
  "original_image_path": "uploads/uuid.jpg",
  "result_image_url": "https://fal.ai/files/...",
  "error_message": null,
  "created_at": "2025-10-30T20:22:52",
  "updated_at": "2025-10-30T20:23:45"
}
```

## Status Flow

```
pending → processing → completed
                  ↘ failed
```

**Polling:** Check status every 2-3 seconds until `completed` or `failed`.

## 3. Display Images

**Original Image:**
```dart
final originalUrl = 'http://localhost:8000/${job.originalImagePath}';
Image.network(originalUrl)
```

**Edited Image:**
```dart
if (job.resultImageUrl != null) {
  Image.network(job.resultImageUrl!)
}
```

## Error Handling

**HTTP Errors:**
- `400`: Bad request (invalid image/prompt)
- `404`: Job not found
- `500`: Server error

**Job Errors:**
- Check `error_message` field when `status == "failed"`

**Example:**
```dart
try {
  final response = await dio.post('/api/jobs', data: formData);
  // Success
} on DioException catch (e) {
  if (e.response?.statusCode == 400) {
    // Handle validation error
  } else if (e.response?.statusCode == 500) {
    // Handle server error
  }
}
```

## Implementation Example

```dart
class ImageEditingService {
  final Dio dio = Dio(BaseOptions(
    baseUrl: 'http://localhost:8000',
    headers: {'Content-Type': 'application/json'},
  ));

  Future<JobResponse> createJob(File image, String prompt) async {
    final formData = FormData.fromMap({
      'image': await MultipartFile.fromFile(image.path),
      'prompt': prompt,
    });

    final response = await dio.post('/api/jobs', data: formData);
    return JobResponse.fromJson(response.data);
  }

  Future<JobResponse> getJobStatus(String jobId) async {
    final response = await dio.get('/api/jobs/$jobId');
    return JobResponse.fromJson(response.data);
  }

  Future<JobResponse> waitForCompletion(String jobId) async {
    while (true) {
      final job = await getJobStatus(jobId);
      
      if (job.status == 'completed') {
        return job;
      } else if (job.status == 'failed') {
        throw Exception(job.errorMessage ?? 'Job failed');
      }
      
      await Future.delayed(Duration(seconds: 2));
    }
  }
}
```

## Prompt Examples

```dart
"add a hat to my head"
"make the sky purple"
"change background to beach"
"add sunglasses"
"make it black and white"
"remove the background"
```

## Notes

- **Processing Time**: 30-120 seconds typically
- **Image Size**: Max 10MB, recommended 512x512 to 2048x2048
- **Model**: `fal-ai/nano-banana/edit` (true image-to-image editing)
- **Synchronous**: Results returned directly, no polling on backend side
