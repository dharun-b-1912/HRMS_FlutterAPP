import '../models/request_category_model.dart';
import '../models/employee_request_model.dart';

abstract class RequestRepository {
  Future<List<RequestCategoryModel>> getRequestCategories();
  Future<List<EmployeeRequestModel>> getEmployeeRequests();
  Future<EmployeeRequestModel> submitRequest(EmployeeRequestModel request);
  Future<void> cancelRequest(String requestId);
}
