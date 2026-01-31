import 'package:flutter/material.dart';
import '../../core/models/ticket.dart';
import '../../core/services/api_service.dart';

class TicketProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Ticket> _tickets = [];
  bool _isLoading = false;
  String? _error;

  List<Ticket> get tickets => _tickets;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Ticket> get redeemedTickets =>
      _tickets.where((t) => t.redeemedAt != null).toList();
  List<Ticket> get unredeemedTickets =>
      _tickets.where((t) => t.redeemedAt == null).toList();
  Future<void> fetchTickets() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _tickets = await _apiService.getTickets();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addTicket(String name) async {
    try {
      await _apiService.addTicket(name);
      await fetchTickets();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTicket(String id) async {
    try {
      await _apiService.deleteTicket(id);
      _tickets.removeWhere((t) => t.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> scanTicket(String qrData) async {
    try {
      await _apiService.scanTicket(qrData);
      await fetchTickets();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
