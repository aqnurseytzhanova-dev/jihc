import 'package:flutter/material.dart';

import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/chat/chat_list_screen.dart';
import '../screens/groups/create_group_screen.dart';
import '../screens/groups/group_discover_screen.dart';
import '../screens/home/main_shell.dart';
import '../screens/misc/about_screen.dart';
import '../screens/misc/contact_screen.dart';
import '../screens/misc/faq_screen.dart';
import '../screens/misc/help_screen.dart';
import '../screens/misc/privacy_screen.dart';
import '../screens/misc/terms_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/settings/settings_screen.dart';

class AppRouter {
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const forgot = '/forgot';
  static const shell = '/shell';
  static const createGroup = '/create-group';
  static const discover = '/discover';
  static const editProfile = '/edit-profile';
  static const chats = '/chats';
  static const notifications = '/notifications';
  static const settings = '/settings';
  static const about = '/about';
  static const help = '/help';
  static const privacy = '/privacy';
  static const faq = '/faq';
  static const terms = '/terms';
  static const contact = '/contact';

  static final routes = <String, WidgetBuilder>{
    onboarding: (_) => const OnboardingScreen(),
    login: (_) => const LoginScreen(),
    register: (_) => const RegisterScreen(),
    forgot: (_) => const ForgotPasswordScreen(),
    shell: (_) => const MainShell(),
    createGroup: (_) => const CreateGroupScreen(),
    discover: (_) => const GroupDiscoverScreen(),
    editProfile: (_) => const EditProfileScreen(),
    chats: (_) => const ChatListScreen(),
    notifications: (_) => const NotificationsScreen(),
    settings: (_) => const SettingsScreen(),
    about: (_) => const AboutScreen(),
    help: (_) => const HelpScreen(),
    privacy: (_) => const PrivacyScreen(),
    faq: (_) => const FaqScreen(),
    terms: (_) => const TermsScreen(),
    contact: (_) => const ContactScreen(),
  };
}
