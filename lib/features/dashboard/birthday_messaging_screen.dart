import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/models.dart';
import '../../services/birthday_messaging_service.dart';
import '../../shared/uppercase_text_formatter.dart';
// Removed missing import

class BirthdayMessagingScreen extends ConsumerStatefulWidget {
  final Client client;
  final bool isToday;

  const BirthdayMessagingScreen({
    super.key,
    required this.client,
    this.isToday = false,
  });

  @override
  ConsumerState<BirthdayMessagingScreen> createState() => _BirthdayMessagingScreenState();
}

class _BirthdayMessagingScreenState extends ConsumerState<BirthdayMessagingScreen> {
  final List<MessageChannel> _selectedChannels = [];
  String _customMessage = '';
  bool _isSending = false;
  final Map<MessageChannel, bool> _sendResults = {};

  @override
  void initState() {
    super.initState();
    _customMessage = BirthdayMessagingService.getPersonalizedBirthdayMessage(widget.client);
  }

  @override
  Widget build(BuildContext context) {
    // Removed unused variables
    
    return Scaffold(
      appBar: AppBar(
        title: Text('🎉 ${widget.client.name}\'s Birthday'),
        backgroundColor: Colors.pink[100],
        foregroundColor: Colors.pink[900],
        elevation: 0,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Birthday Header
                _buildBirthdayHeader(),
                const SizedBox(height: 24),
                
                // Message Channels Selection
                _buildChannelSelection(),
                const SizedBox(height: 24),
                
                // Custom Message Editor
                _buildMessageEditor(),
                const SizedBox(height: 32),
                
                // Send Button
                _buildSendButton(),
                const SizedBox(height: 24),
                
                // Send Results
                if (_sendResults.isNotEmpty) _buildSendResults(),
              ],
            ),
          ),
          

        ],
      ),
    );
  }

  Widget _buildBirthdayHeader() {
    final age = widget.client.age;
    final birthday = widget.client.dateOfBirth;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.pink[100]!, Colors.purple[100]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.pink.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: Colors.white,
            child: Text(
              '🎂',
              style: TextStyle(fontSize: 32),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Happy Birthday!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.pink[800],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.client.name,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.purple[800],
                  ),
                ),
                if (age != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Turning $age today!',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.purple[600],
                    ),
                  ),
                ],
                if (birthday != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('EEEE, MMMM d').format(birthday),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.purple[500],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChannelSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Send Birthday Wishes Via:',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 16),
        
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: MessageChannel.values.map((channel) {
            final isSelected = _selectedChannels.contains(channel);
            final isAvailable = _isChannelAvailable(channel);
            
            return FilterChip(
              selected: isSelected,
              onSelected: isAvailable ? (selected) {
                setState(() {
                  if (selected) {
                    _selectedChannels.add(channel);
                  } else {
                    _selectedChannels.remove(channel);
                  }
                });
              } : null,
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getChannelIcon(channel),
                    size: 18,
                    color: isSelected ? Colors.white : Colors.grey[600],
                  ),
                  const SizedBox(width: 8),
                  Text(_getChannelLabel(channel)),
                ],
              ),
              backgroundColor: isAvailable ? Colors.grey[100] : Colors.grey[50],
              selectedColor: _getChannelColor(channel),
              checkmarkColor: Colors.white,
              disabledColor: Colors.grey[300],
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[700],
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            );
          }).toList(),
        ),
        
        if (_selectedChannels.isEmpty) ...[
          const SizedBox(height: 12),
          Text(
            'Please select at least one channel to send birthday wishes',
            style: TextStyle(
              color: Colors.orange[700],
              fontSize: 14,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMessageEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Birthday Message:',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 16),
        
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            maxLines: 8,
            decoration: InputDecoration(
              hintText: 'Type your heartfelt birthday message...',
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
              hintStyle: TextStyle(color: Colors.grey[500]),
            ),
            controller: TextEditingController(text: _customMessage),
            onChanged: (value) => _customMessage = value,
            inputFormatters: [UppercaseTextFormatter()],
          ),
        ),
        
        const SizedBox(height: 12),
        
        Row(
          children: [
            IconButton(
              onPressed: () {
                setState(() {
                  _customMessage = BirthdayMessagingService.getRandomBirthdayMessage();
                });
              },
              icon: Icon(Icons.shuffle, color: Colors.blue[600]),
              tooltip: 'Get Random Message',
            ),
            Text(
              'Click to get a different heartfelt message',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSendButton() {
    final canSend = _selectedChannels.isNotEmpty && _customMessage.trim().isNotEmpty;
    
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: canSend && !_isSending ? _sendBirthdayWishes : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.pink[600],
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
        ),
        child: _isSending
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text('Sending...'),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.send),
                  const SizedBox(width: 8),
                  Text('Send Birthday Wishes (${_selectedChannels.length})'),
                ],
              ),
      ),
    );
  }

  Widget _buildSendResults() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Send Results:',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 16),
          
          ..._sendResults.entries.map((entry) {
            final channel = entry.key;
            final success = entry.value;
            
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(
                    success ? Icons.check_circle : Icons.error,
                    color: success ? Colors.green : Colors.red,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    _getChannelIcon(channel),
                    size: 18,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _getChannelLabel(channel),
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[700],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    success ? 'Sent' : 'Failed',
                    style: TextStyle(
                      color: success ? Colors.green[700] : Colors.red[700],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  bool _isChannelAvailable(MessageChannel channel) {
    switch (channel) {
      case MessageChannel.whatsapp:
      case MessageChannel.sms:
      case MessageChannel.call:
        return widget.client.phone != null && widget.client.phone!.isNotEmpty;
      case MessageChannel.email:
        return widget.client.email != null && widget.client.email!.isNotEmpty;
    }
  }

  IconData _getChannelIcon(MessageChannel channel) {
    switch (channel) {
      case MessageChannel.whatsapp:
        return Icons.chat; // Using chat icon instead of WhatsApp
      case MessageChannel.sms:
        return Icons.sms;
      case MessageChannel.email:
        return Icons.email;
      case MessageChannel.call:
        return Icons.phone;
    }
  }

  String _getChannelLabel(MessageChannel channel) {
    switch (channel) {
      case MessageChannel.whatsapp:
        return 'WhatsApp';
      case MessageChannel.sms:
        return 'SMS';
      case MessageChannel.email:
        return 'Email';
      case MessageChannel.call:
        return 'Call';
    }
  }

  Color _getChannelColor(MessageChannel channel) {
    switch (channel) {
      case MessageChannel.whatsapp:
        return Colors.green[600]!;
      case MessageChannel.sms:
        return Colors.blue[600]!;
      case MessageChannel.email:
        return Colors.orange[600]!;
      case MessageChannel.call:
        return Colors.purple[600]!;
    }
  }

  Future<void> _sendBirthdayWishes() async {
    if (_selectedChannels.isEmpty) return;
    
    setState(() {
      _isSending = true;
      _sendResults.clear();
    });
    
    try {
      final results = await BirthdayMessagingService.sendBirthdayWishes(
        client: widget.client,
        channels: _selectedChannels,
        customMessage: _customMessage,
      );
      
      setState(() {
        _sendResults.addAll(results);
        _isSending = false;
      });
      
      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Birthday wishes sent successfully!'),
            backgroundColor: Colors.green[600],
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      
      // TODO: Create touchpoint in CRM
      _createBirthdayTouchpoint();
      
    } catch (e) {
      setState(() {
        _isSending = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sending birthday wishes: $e'),
            backgroundColor: Colors.red[600],
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _createBirthdayTouchpoint() {
    // TODO: Integrate with your existing touchpoint creation logic
    // This should create a touchpoint record in your CRM
    // showing that birthday wishes were sent
    debugPrint('Creating birthday touchpoint for ${widget.client.name}');
  }
}
