import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/models/ticket.dart';
import '../../core/widgets/custom_alert_dialog.dart';
import 'add_ticket_dialog.dart';
import '../../features/scanner/scanner_page.dart';
import '../../features/profile/profile_page.dart';
import 'ticket_details_page.dart';
import 'tickets_provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TicketProvider>().fetchTickets();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Tickets',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicator: BoxDecoration(
            color: Colors.white24,
            borderRadius: BorderRadius.circular(8),
          ),
          labelStyle: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Unredeemed'),
            Tab(text: 'Redeemed'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ScannerPage()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ProfilePage()));
            },
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _TicketList(filter: (p) => p.tickets),
          _TicketList(filter: (p) => p.unredeemedTickets),
          _TicketList(filter: (p) => p.redeemedTickets),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(context: context, builder: (_) => const AddTicketDialog());
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _TicketList extends StatelessWidget {
  final List<Ticket> Function(TicketProvider) filter;
  const _TicketList({required this.filter});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<TicketProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.tickets.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        final tickets = filter(provider);
        if (tickets.isEmpty) {
          return const Center(child: Text('No tickets found'));
        }
        return RefreshIndicator(
          onRefresh: () => provider.fetchTickets(),
          child: ListView.separated(
            itemCount: tickets.length,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final ticket = tickets[index];
              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: theme.cardTheme.shadowColor ?? Colors.black12,
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Card(
                  margin: EdgeInsets.zero,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => TicketDetailsPage(ticket: ticket),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 72,
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ticket.name,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Chip(
                                      label: Text(
                                        ticket.status.toUpperCase(),
                                        style: TextStyle(
                                          color: ticket.status == 'REDEEMED'
                                              ? Colors.green
                                              : Colors.orange,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                      backgroundColor:
                                          ticket.status == 'REDEEMED'
                                          ? Colors.green.withOpacity(0.12)
                                          : Colors.orange.withOpacity(0.12),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      DateFormat.yMMMd().format(
                                        ticket.createdAt,
                                      ),
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.delete_outline,
                              color: theme.colorScheme.error,
                            ),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (ctx) => CustomAlertDialog(
                                  title: 'Delete Ticket',
                                  content:
                                      'Are you sure you want to delete "${ticket.name}"? This action cannot be undone.',
                                  type: AlertType.warning,
                                  confirmText: 'Delete',
                                  showCancel: true,
                                  onConfirm: () {
                                    provider.deleteTicket(ticket.id);
                                    Navigator.of(ctx).pop();
                                  },
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
