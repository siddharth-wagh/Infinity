import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import '../models/shardul_models.dart';
import '../services/shardul_service.dart';
import '../../../shared/uppercase_text_formatter.dart';

class ShardulClientDropdown extends HookWidget {
  final Function(ShardulClient) onClientSelected;

  const ShardulClientDropdown({
    super.key,
    required this.onClientSelected,
  });

  @override
  Widget build(BuildContext context) {
    final searchController = useTextEditingController();
    final clients = useState<List<ShardulClient>>([]);
    final filteredClients = useState<List<ShardulClient>>([]);
    final isLoading = useState(true);
    final shardulService = ShardulService();

    // Fetch clients on mount
    useEffect(() {
      Future<void> fetchClients() async {
        isLoading.value = true;
        final fetchedClients = await shardulService.fetchClients();
        clients.value = fetchedClients;
        filteredClients.value = fetchedClients;
        isLoading.value = false;
      }
      
      fetchClients();
      return null;
    }, []);

    // Filter clients based on search
    void filterClients(String query) {
      if (query.isEmpty) {
        filteredClients.value = clients.value;
      } else {
        filteredClients.value = clients.value
            .where((client) =>
                client.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '👤 Select Client',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF667EEA),
            ),
          ),
          const SizedBox(height: 12),
          
          // Search field
          TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: 'Search by name...',
              prefixIcon: const Icon(Icons.search, color: Color(0xFF667EEA)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF667EEA), width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            onChanged: filterClients,
          ),
          const SizedBox(height: 12),

          // Client list
          if (isLoading.value)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            )
          else if (filteredClients.value.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'No clients found',
                style: TextStyle(color: Colors.grey),
              ),
            )
          else
            Container(
              constraints: const BoxConstraints(maxHeight: 300),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: filteredClients.value.length,
                itemBuilder: (context, index) {
                  final client = filteredClients.value[index];
                  return InkWell(
                    onTap: () => onClientSelected(client),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.grey[200]!,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                client.name[0].toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  client.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                if (client.email != null || client.phone != null)
                                  Text(
                                    client.email ?? client.phone ?? '',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: Color(0xFF667EEA),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

          const SizedBox(height: 12),

          // Add new client button
          OutlinedButton.icon(
            onPressed: () {
              // TODO: Open add client dialog
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Add new client feature coming soon!'),
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Add New Client'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF667EEA),
              side: const BorderSide(color: Color(0xFF667EEA)),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}








import '../models/shardul_models.dart';
import '../services/shardul_service.dart';
import '../../../shared/uppercase_text_formatter.dart';

class ShardulClientDropdown extends HookWidget {
  final Function(ShardulClient) onClientSelected;

  const ShardulClientDropdown({
    super.key,
    required this.onClientSelected,
  });

  @override
  Widget build(BuildContext context) {
    final searchController = useTextEditingController();
    final clients = useState<List<ShardulClient>>([]);
    final filteredClients = useState<List<ShardulClient>>([]);
    final isLoading = useState(true);
    final shardulService = ShardulService();

    // Fetch clients on mount
    useEffect(() {
      Future<void> fetchClients() async {
        isLoading.value = true;
        final fetchedClients = await shardulService.fetchClients();
        clients.value = fetchedClients;
        filteredClients.value = fetchedClients;
        isLoading.value = false;
      }
      
      fetchClients();
      return null;
    }, []);

    // Filter clients based on search
    void filterClients(String query) {
      if (query.isEmpty) {
        filteredClients.value = clients.value;
      } else {
        filteredClients.value = clients.value
            .where((client) =>
                client.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '👤 Select Client',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF667EEA),
            ),
          ),
          const SizedBox(height: 12),
          
          // Search field
          TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: 'Search by name...',
              prefixIcon: const Icon(Icons.search, color: Color(0xFF667EEA)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF667EEA), width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            onChanged: filterClients,
          ),
          const SizedBox(height: 12),

          // Client list
          if (isLoading.value)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            )
          else if (filteredClients.value.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'No clients found',
                style: TextStyle(color: Colors.grey),
              ),
            )
          else
            Container(
              constraints: const BoxConstraints(maxHeight: 300),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: filteredClients.value.length,
                itemBuilder: (context, index) {
                  final client = filteredClients.value[index];
                  return InkWell(
                    onTap: () => onClientSelected(client),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.grey[200]!,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                client.name[0].toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  client.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                if (client.email != null || client.phone != null)
                                  Text(
                                    client.email ?? client.phone ?? '',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: Color(0xFF667EEA),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

          const SizedBox(height: 12),

          // Add new client button
          OutlinedButton.icon(
            onPressed: () {
              // TODO: Open add client dialog
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Add new client feature coming soon!'),
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Add New Client'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF667EEA),
              side: const BorderSide(color: Color(0xFF667EEA)),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}



























