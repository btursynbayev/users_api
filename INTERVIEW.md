# Interview practice

Twenty three-sentence draft answers grounded in this repository. The lecture’s exact question bank was not included in the supplied files; compare these prompts with the slides, correct gaps, and star any answer that exceeds 40 seconds in a spoken rehearsal.

## 1. What is a StatelessWidget?

A StatelessWidget describes UI whose configuration comes from its inputs and whose own object stores no changing state. In this app, HomeScreen is a StatelessWidget in lib/main.dart and delegates the user list to UsersScreen. When data changes, the provider notifies dependents and Flutter builds a new widget configuration rather than mutating the old one.

## 2. What is a StatefulWidget?

A StatefulWidget is a widget whose State object can retain mutable UI state across rebuilds. ProfileScreen uses State to manage photo selection and permission flow in lib/features/profile/profile_screen.dart. The State has a lifecycle, so asynchronous work must check mounted before touching its BuildContext.

## 3. What does setState do?

setState marks a State object as needing a rebuild after its local data changes. The app mostly keeps shared state in ChangeNotifiers, while screen-local interactions belong in their owning State object. Calling setState does not save data or make an asynchronous operation safe after the widget is disposed.

## 4. What is ChangeNotifier?

ChangeNotifier is a simple observable object that announces when its state has changed. UsersModel in lib/features/users/users_model.dart tracks loading, errors, cached data, and fetched users. notifyListeners schedules dependent widgets to rebuild; it does not itself perform networking or persist state.

## 5. What does Provider solve?

Provider makes an object available to a subtree and connects its lifecycle or notifications to widgets. MultiProvider in lib/main.dart provides SettingsModel, UsersModel, and AuthModel above the app screens. Placing a provider above MaterialApp lets routes share one instance instead of constructing duplicate state.

## 6. What is the difference between watch, read, and select?

watch subscribes to changes, read gets an object once, and select subscribes to one derived value. UsersScreen watches UsersModel while Retry reads it only inside its button callback. Using read in build would miss updates, while watching an entire large model can rebuild more UI than needed.

## 7. What is a Future?

A Future represents a result that will become available later or an asynchronous failure. UserRepository.getAll returns a Future<UsersResult> in lib/features/users/user_repository.dart. A Future completes once, so repeated refreshes need explicit loading and error transitions in the model.

## 8. What is REST in this app?

REST is a style of HTTP API where resources are addressed by URLs and manipulated with HTTP methods. ApiClient.get and post send requests to the users resource in lib/core/api/api_client.dart. The HTTP method alone does not validate a response; this client checks status codes before callers decode the body.

## 9. Why use Uri.https?

Uri.https builds a correctly encoded HTTPS URI from a host, path, and query parameters. ApiClient.get and post use it to construct requests in lib/core/api/api_client.dart. Keeping path and query components separate avoids hand-built URL escaping bugs and makes HTTPS the default.

## 10. What are watch, read, and select?

They are Provider context operations for subscribing to state, accessing it once, or observing one selected value. SettingsScreen watches SettingsModel to show current preferences and reads it in callbacks that update them. The choice controls rebuild behavior, so use watch for rendered state and read for event handlers.

## 11. Why map network errors to app exceptions?

Mapping transport and status failures to a small exception family gives the UI stable error cases. ApiClient maps socket, timeout, status, and decoding failures into ApiException subclasses in lib/core/api/api_client.dart. The screen can then render a retry state without knowing whether the server returned 404 or the phone went offline.

## 12. How should JSON become a model?

JSON should be validated and converted at the data boundary into typed model objects. User.fromJson and its nested parsers live in lib/features/users/user.dart, called by HttpUserRepository. A cast failure should be translated into a domain error at the repository boundary instead of crashing a screen.

## 13. What does nullable mean in Dart?

A nullable type explicitly allows a value to be absent, written with a question mark such as String?. User.website is nullable in lib/features/users/user.dart because the API may omit a website. Null safety moves the absence check to compile time, but the parser still has to match the server’s actual JSON.

## 14. Why can JSON numbers be int or double?

JSON has one number category, while Dart decoders may represent whole values as int and fractional values as double. Geo coordinates are parsed as numeric values in lib/features/users/user.dart. A direct `as double` cast rejects an integer such as 43, so normalize with num.toDouble() when both forms are valid.

## 15. What is the repository pattern?

A repository hides where data comes from behind a small application-facing interface. UserRepository is declared in lib/features/users/user_repository.dart and has an HTTP implementation there. The model can be tested against deterministic data without depending on sockets or API timing.

## 16. Why use a fake repository?

A fake repository provides controlled data or failures without contacting a real service. FakeUserRepository in lib/features/users/fake_user_repository.dart returns two users for the USE_FAKES build. A fake makes demonstrations repeatable offline, while it must remain separate from the production HTTP implementation.

## 17. How does the offline cache work?

An offline cache stores a prior successful result so the app can show useful data when a request cannot connect. HttpUserRepository saves and loads UsersCache in lib/features/users/user_repository.dart. The cache is a fallback for a connection failure; server errors should not silently masquerade as fresh cached data.

## 18. Why use secure storage for a token?

Secure storage delegates secret persistence to platform-protected storage rather than ordinary preferences. SecureStore wraps flutter_secure_storage in lib/core/storage/secure_store.dart. Secure storage reduces exposure at rest but does not replace token expiry, logout, or server-side authorization.

## 19. Why check mounted after awaiting?

After an asynchronous gap, a State object may have been removed from the widget tree. ProfileScreen checks mounted after permission and image-picker work in lib/features/profile/profile_screen.dart. Using its BuildContext after disposal can trigger an exception, so the check must happen after the await.

## 20. What is a widget test?

A widget test pumps a widget tree and checks visible behavior using Flutter’s test framework. UsersScreen tests live in test/features/users/users_screen_test.dart. A fake repository lets those checks cover loading, data, and errors without depending on network availability.

## Stories to personalize before telling

### Bug story: numeric JSON type

The user list failed while parsing a coordinate because the API returned a numeric value in a different Dart runtime type than the parser expected. My first guess was that the request or server response had failed, but the stack trace pointed to the `Geo.fromJson` cast in `lib/features/users/user.dart`. I normalized the number at the parsing boundary and added repository coverage for malformed input; since then I check real payload types instead of assuming their representation.

*Confirm that this reflects the exact fix and timeline you experienced before using it as a personal story.*

### Design decision: inject the HTTP client

I kept the HTTP client behind `ApiClient` and injected it instead of letting each repository create networking state. A global client would have made tests harder to isolate and would have coupled repository logic to one concrete transport. Injecting the client keeps request construction centralized and lets tests provide controlled responses.

### What I would change in the next project

I would start with the fake repository and state branches before wiring the real API. That would let me finish loading, empty, error, and retry behavior against stable data before server quirks entered the screen code. I would then replace the data source behind the same repository interface and keep the screen contract unchanged.

*Treat this as a draft, not a claim about your actual development process; make it specific to what happened in Lab 2.*
