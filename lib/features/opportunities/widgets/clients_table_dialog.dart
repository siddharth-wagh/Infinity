import 'package:flutter/material.dart';
import '../models/opportunity_type.dart';

class ClientsTableDialog extends StatefulWidget {
  final OpportunityType opportunityType;
  final List<OpportunityClient> clients;
  final Function(String clientId, bool called) onCallStatusChanged;
  final Function(String clientId) onClientDeleted;

  const ClientsTableDialog({
    super.key,
    required this.opportunityType,
    required this.clients,
    required this.onCallStatusChanged,
    required this.onClientDeleted,
  });

  @override
  State<ClientsTableDialog> createState() => _ClientsTableDialogState();
}

class _ClientsTableDialogState extends State<ClientsTableDialog> {
  late List<OpportunityClient> _clients;

  @override
  void initState() {
    super.initState();
    _clients = List.from(widget.clients);
  }

  void _toggleCallStatus(String clientId, bool currentStatus) {
    setState(() {
      final index = _clients.indexWhere((c) => c.id == clientId);
      if (index != -1) {
        _clients[index] = _clients[index].copyWith(callMade: !currentStatus);
      }
    });
    widget.onCallStatusChanged(clientId, !currentStatus);
  }

  void _deleteClient(String clientId) {
    // Show confirmation dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Client'),
        content: const Text(
          'Are you sure you want to remove this client from the opportunities list?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _clients.removeWhere((c) => c.id == clientId);
              });
              widget.onClientDeleted(clientId);
              Navigator.pop(context);
              
              // Show snackbar
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Client removed from opportunities list'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final urgencyColor = Color(widget.opportunityType.urgency.colorValue);
    
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.85,
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: urgencyColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.people,
                    color: urgencyColor,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.opportunityType.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_clients.length} clients found',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Table
            Expanded(
              child: _clients.isEmpty
                  ? _buildEmptyState()
                  : _buildClientsTable(urgencyColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 64,
            color: Colors.green.shade300,
          ),
          const SizedBox(height: 16),
          const Text(
            'No clients in this opportunity',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'All clients have been contacted or removed',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClientsTable(Color urgencyColor) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: urgencyColor.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 60,
                  child: Text(
                    'Sr.No',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Name',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Phone Number',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Additional Info',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ),
                SizedBox(
                  width: 180,
                  child: Text(
                    'Did you make the call?',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ),
                const SizedBox(width: 60),
              ],
            ),
          ),
          
          // Table Body
          Expanded(
            child: ListView.builder(
              itemCount: _clients.length,
              itemBuilder: (context, index) {
                final client = _clients[index];
                return _buildTableRow(
                  index: index + 1,
                  client: client,
                  urgencyColor: urgencyColor,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableRow({
    required int index,
    required OpportunityClient client,
    required Color urgencyColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: index % 2 == 0 ? Colors.grey.shade50 : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Colors.grey.shade200,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Serial Number
          SizedBox(
            width: 60,
            child: Text(
              '$index',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          
          // Name
          Expanded(
            flex: 3,
            child: Text(
              client.name,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          
          // Phone Number
          Expanded(
            flex: 2,
            child: Text(
              client.phone,
              style: TextStyle(
                color: Colors.grey.shade700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          
          // Additional Info
          Expanded(
            flex: 2,
            child: Text(
              client.additionalInfo ?? '-',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          
          // Call Status Checkbox
          SizedBox(
            width: 180,
            child: Row(
              children: [
                Checkbox(
                  value: client.callMade,
                  onChanged: (value) {
                    _toggleCallStatus(client.id, client.callMade);
                  },
                  activeColor: Colors.green,
                ),
                const SizedBox(width: 8),
                Text(
                  client.callMade ? 'Yes' : 'No',
                  style: TextStyle(
                    color: client.callMade ? Colors.green : Colors.grey.shade600,
                    fontWeight: client.callMade ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
          
          // Delete Button
          SizedBox(
            width: 60,
            child: IconButton(
              icon: const Icon(
                Icons.close,
                color: Colors.red,
              ),
              tooltip: 'Remove from list',
              onPressed: () => _deleteClient(client.id),
            ),
          ),
        ],
      ),
    );
  }
}















































