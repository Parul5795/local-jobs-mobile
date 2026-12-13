import 'user_model.dart';

sealed class GoogleAuthOutcome {
  const GoogleAuthOutcome();
}

class GoogleAuthSucceeded extends GoogleAuthOutcome {
  final UserModel user;

  const GoogleAuthSucceeded(this.user);
}

class GoogleAccountTypeSelectionRequired extends GoogleAuthOutcome {
  const GoogleAccountTypeSelectionRequired();
}
