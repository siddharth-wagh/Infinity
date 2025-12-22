import '../../../data/models.dart';
import '../models/opportunity_type.dart';

class OpportunityService {
  /// Identify clients with no touchpoints this year
  List<OpportunityClient> findClientsWithNoTouchpoints(List<Client> clients) {
    final currentYear = DateTime.now().year;
    final results = <OpportunityClient>[];

    for (final client in clients) {
      // Check if client has any touchpoints in the current year
      final hasCurrentYearTouchpoint = client.touchpoints?.any((tp) {
        try {
          return tp.date.year == currentYear;
        } catch (e) {
          return false;
        }
      }) ?? false;

      if (!hasCurrentYearTouchpoint) {
        results.add(OpportunityClient(
          id: client.id,
          name: client.name,
          phone: client.phone ?? 'No phone',
          type: OpportunityType.noTouchpoints,
          additionalInfo: 'Last contact: ${_getLastTouchpointDate(client)}',
        ));
      }
    }

    return results;
  }

  /// Identify clients aged 30+ without retirement plan
  List<OpportunityClient> findClientsWithoutRetirement(List<Client> clients) {
    final results = <OpportunityClient>[];

    for (final client in clients) {
      if (client.age >= 30) {
        // Check if client has retirement goal
        final hasRetirementGoal = client.goals?.any((goal) =>
          goal.type == GoalType.retirement
        ) ?? false;

        if (!hasRetirementGoal) {
          results.add(OpportunityClient(
            id: client.id,
            name: client.name,
            phone: client.phone ?? 'No phone',
            type: OpportunityType.noRetirement,
            additionalInfo: 'Age: ${client.age}',
          ));
        }
      }
    }

    return results;
  }

  /// Identify clients aged 30+ without child education plan
  List<OpportunityClient> findClientsWithoutChildEducation(List<Client> clients) {
    final results = <OpportunityClient>[];

    for (final client in clients) {
      if (client.age >= 30) {
        // Check if client has child education goal
        final hasChildEducationGoal = client.goals?.any((goal) =>
          goal.type == GoalType.education
        ) ?? false;

        if (!hasChildEducationGoal) {
          results.add(OpportunityClient(
            id: client.id,
            name: client.name,
            phone: client.phone ?? 'No phone',
            type: OpportunityType.noChildEducation,
            additionalInfo: 'Age: ${client.age}',
          ));
        }
      }
    }

    return results;
  }

  /// Identify married clients without term insurance
  List<OpportunityClient> findMarriedClientsWithoutTermInsurance(List<Client> clients) {
    final results = <OpportunityClient>[];

    for (final client in clients) {
      // Check if married
      if (client.maritalStatus?.toLowerCase() == 'married') {
        // Check if has term insurance
        final hasTermInsurance = client.insurances?.any((insurance) =>
          insurance.type.toLowerCase().contains('term') ||
          insurance.type.toLowerCase().contains('life')
        ) ?? false;

        if (!hasTermInsurance) {
          results.add(OpportunityClient(
            id: client.id,
            name: client.name,
            phone: client.phone ?? 'No phone',
            type: OpportunityType.noTermInsurance,
            additionalInfo: 'Marital status: Married',
          ));
        }
      }
    }

    return results;
  }

  /// Identify clients with goal investment shortfall
  List<OpportunityClient> findClientsWithGoalShortfall(List<Client> clients) {
    final results = <OpportunityClient>[];

    for (final client in clients) {
      if (client.goals != null && client.goals!.isNotEmpty) {
        for (final goal in client.goals!) {
          final currentAmount = goal.currentAmount ?? 0;
          final targetAmount = goal.targetAmount;
          
          // Check if significantly short of goal (less than 50% of target)
          if (currentAmount < targetAmount * 0.5) {
            final shortfall = targetAmount - currentAmount;
            final goalTypeName = goal.type.name.toUpperCase();
            results.add(OpportunityClient(
              id: client.id,
              name: client.name,
              phone: client.phone ?? 'No phone',
              type: OpportunityType.goalShortfall,
              additionalInfo: 'Shortfall: ₹${(shortfall / 100000).toStringAsFixed(1)}L for $goalTypeName',
            ));
            break; // Only add once per client
          }
        }
      }
    }

    return results;
  }

  /// Identify clients without medical insurance
  List<OpportunityClient> findClientsWithoutMedicalInsurance(List<Client> clients) {
    final results = <OpportunityClient>[];

    for (final client in clients) {
      // Check if has medical/health insurance
      final hasMedicalInsurance = client.insurances?.any((insurance) =>
        insurance.type.toLowerCase().contains('health') ||
        insurance.type.toLowerCase().contains('medical') ||
        insurance.type.toLowerCase().contains('mediclaim')
      ) ?? false;

      if (!hasMedicalInsurance) {
        results.add(OpportunityClient(
          id: client.id,
          name: client.name,
          phone: client.phone ?? 'No phone',
          type: OpportunityType.noMedicalInsurance,
          additionalInfo: client.dependants != null 
            ? 'Dependants: ${client.dependants}' 
            : 'No dependants info',
        ));
      }
    }

    return results;
  }

  /// Get all opportunities for a list of clients
  Map<OpportunityType, List<OpportunityClient>> getAllOpportunities(List<Client> clients) {
    return {
      OpportunityType.noTouchpoints: findClientsWithNoTouchpoints(clients),
      OpportunityType.noRetirement: findClientsWithoutRetirement(clients),
      OpportunityType.noChildEducation: findClientsWithoutChildEducation(clients),
      OpportunityType.noTermInsurance: findMarriedClientsWithoutTermInsurance(clients),
      OpportunityType.goalShortfall: findClientsWithGoalShortfall(clients),
      OpportunityType.noMedicalInsurance: findClientsWithoutMedicalInsurance(clients),
    };
  }

  String _getLastTouchpointDate(Client client) {
    if (client.touchpoints == null || client.touchpoints!.isEmpty) {
      return 'Never';
    }

    try {
      final dates = client.touchpoints!
          .map((tp) => tp.date)
          .toList();

      if (dates.isEmpty) return 'Never';

      dates.sort((a, b) => b.compareTo(a));
      final lastDate = dates.first;
      
      final now = DateTime.now();
      final difference = now.difference(lastDate).inDays;

      if (difference == 0) return 'Today';
      if (difference == 1) return 'Yesterday';
      if (difference < 30) return '$difference days ago';
      if (difference < 365) return '${(difference / 30).floor()} months ago';
      
      return '${lastDate.day}/${lastDate.month}/${lastDate.year}';
    } catch (e) {
      return 'Never';
    }
  }
}

