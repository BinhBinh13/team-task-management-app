import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../core/storage/token_storage.dart';

class TaskController extends ChangeNotifier {
  final Dio _dio = Dio();
  final TokenStorage _tokenStorage = TokenStorage();

  List<dynamic> activeTasks = [];
  List<dynamic> taskRequests = [];
  bool loading = false;
  String? errorMessage;

  // Hàm khởi tạo để thêm cấu hình Base URL từ hệ thống của bạn
  TaskController() {
    _dio.options.baseUrl = ApiConstants.baseUrl; // Sử dụng hằng số có sẵn của bạn
  }

  // Hàm hỗ trợ lấy Access Token và gán vào Header của request
  Future<Options> _getAuthOptions() async {
    final token = await _tokenStorage.getAccessToken();
    return Options(headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    });
  }

  // 1. LẤY DANH SÁCH TASK REQUEST VÀ TASK ĐANG LÀM TỪ DATABASE
  Future<void> fetchTasksForMember(String email) async {
    loading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final options = await _getAuthOptions();
      
      // Gọi đồng thời cả 2 API để tối ưu hóa tốc độ tải trang
      final responses = await Future.wait([
        _dio.get('/tasks/active?email=$email', options: options),
        _dio.get('/tasks/requests?email=$email', options: options),
      ]);

      activeTasks = responses[0].data;
      taskRequests = responses[1].data;
    } on DioException catch (e) {
      errorMessage = e.response?.data['message']?.toString() ?? 'Không thể tải dữ liệu nhiệm vụ';
    } catch (e) {
      errorMessage = 'Lỗi kết nối hệ thống';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // 2. CHẤP NHẬN TASK REQUEST
  Future<bool> acceptTaskRequest(dynamic taskId, String email) async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.post('/tasks/$taskId/accept', options: options);
      
      if (response.statusCode == 200) {
        // Tải lại dữ liệu mới từ DB sau khi chấp nhận thành công
        await fetchTasksForMember(email);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // 3. TỪ CHỐI TASK REQUEST
  Future<bool> declineTaskRequest(dynamic taskId, String email) async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.post('/tasks/$taskId/decline', options: options);
      
      if (response.statusCode == 200) {
        await fetchTasksForMember(email);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // 4. CẬP NHẬT THỜI GIAN THỰC HIỆN TASK (START / END)
  Future<bool> updateTaskTime(dynamic taskId, {String? startTime, String? endTime}) async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.put(
        '/api/tasks/$taskId/time',
        data: {
          if (startTime != null) 'startTime': startTime,
          if (endTime != null) 'endTime': endTime,
        },
        options: options,
      );
      
      if (response.statusCode == 200) {
        // Cập nhật trực tiếp vào State local để tối ưu giao diện không cần reload toàn trang
        final index = activeTasks.indexWhere((t) => t['id'] == taskId);
        if (index != -1) {
          if (startTime != null) activeTasks[index]['startTime'] = startTime;
          if (endTime != null) activeTasks[index]['endTime'] = endTime;
          notifyListeners();
        }
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // 5. VIẾT BÌNH LUẬN (COMMENT) LÊN TASK
  Future<bool> addComment(dynamic taskId, String content) async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.post(
        '/api/tasks/$taskId/comments',
        data: {'content': content},
        options: options,
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final index = activeTasks.indexWhere((t) => t['id'] == taskId);
        if (index != -1) {
          // Thêm comment mới vào danh sách hiển thị
          if (activeTasks[index]['comments'] == null) {
            activeTasks[index]['comments'] = [];
          }
          activeTasks[index]['comments'].add(content);
          notifyListeners();
        }
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}