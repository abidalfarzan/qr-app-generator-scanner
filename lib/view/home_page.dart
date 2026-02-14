import 'package:flutter/material.dart';
import 'package:generascanify/model/tickets.dart';
import 'package:generascanify/services/api_services.dart';
import 'package:generascanify/view/scanner_page.dart';
import 'package:generascanify/view/generator_page.dart';
import 'package:generascanify/view/detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiServices _api = ApiServices();
  List<Ticket> _tickets = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshTickets();
  }

  Future<void> _deleteTicket(String id) async {
    await _api.deleteTicket(id);
    _refreshTickets();
  }

  Future<void> _refreshTickets() async {
    setState(() => _isLoading = true);
    try {
      final data = await _api.getTickets();
      setState(() => _tickets = data);
    } catch (e) {
      setState(() => _tickets = []);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),

      // ================= APP BAR =================
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(68),
        child: AppBar(
          elevation: 0,
          backgroundColor: const Color(0xFF30C78B),
          title: const Text(
            'Scanify',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          actions: [
            FloatingActionButton(
              mini: true,
              backgroundColor: const Color(0xFF62D8A9),
              child: Icon(Icons.qr_code, color: Colors.white),
              elevation: 2, // Bayangan pas diam (tipis)
              hoverElevation: 4, // Bayangan pas kursor di atasnya (khusus web/desktop)
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ScannerPage()),
                ).then((_) => _refreshTickets());
              },
            ),
            const SizedBox(width: 18),
          ],
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
          ),
        ),
      ),

      // ================= BODY =================
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Guest tickets',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _refreshTickets,
                        child: ListView.separated(
                          itemCount: _tickets.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final ticket = _tickets[index];

                            Color badgeColor;
                            String badgeText;

                            if (ticket.status.toLowerCase() == 'redeemed') {
                              badgeColor = Colors.green;
                              badgeText = 'Redeemed';
                            } else if (ticket.status.toLowerCase() == 'vip') {
                              badgeColor = Colors.blue;
                              badgeText = 'VIP';
                            } else {
                              badgeColor = Colors.grey;
                              badgeText = 'Unredeemed';
                            }

                            return Card(
                              elevation: 1,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          DetailPage(ticket: ticket),
                                    ),
                                  ).then((_) => _refreshTickets());
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              ticket.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              ticket.status,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: Colors.black54,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              ticket.status,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.black38,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: badgeColor.withValues(
                                                alpha: 0.15,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              badgeText,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: badgeColor,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              color: Colors.red,
                                              size: 20,
                                            ),
                                            onPressed: () =>
                                                _deleteTicket(ticket.id),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),

      // ================= FAB (SCAN) =================
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF30C78B),
        child: const Icon(Icons.add, size: 30),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const GeneratorPage()),
        ).then((_) => _refreshTickets()),
      ),
    );
  }
}
