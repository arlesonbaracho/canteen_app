enum UserRole { vendor, operator, admin }

String roleToString(UserRole r) => r.toString().split('.').last;
UserRole stringToRole(String s) => UserRole.values.firstWhere((v) => roleToString(v) == s);
