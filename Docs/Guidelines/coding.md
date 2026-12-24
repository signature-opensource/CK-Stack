# Coding rules

Rules for writing the code of this stack, in C# and in TypeScript. They apply to people and to coding agents alike.
Each one comes from a case of the stack: the case is given, so that the rule can be weighed rather than recited.

## C#: the monitor is a parameter

**A method that logs takes the `IActivityMonitor` as its first parameter. A class doesn't keep it in a field or a
property.** The monitor belongs to the activity that runs, not to an object: a monitor is not thread-safe (it detects
concurrent use and throws), and an object can outlive the call that gave it the monitor, or be called later from another
activity. A captured monitor also hides that a method logs: its signature no longer says so.

```csharp
// No:  new TypeAnalyzer( monitor, typeCache ).Analyze( type );
// Yes: new TypeAnalyzer( typeCache ).Analyze( monitor, type );
public bool Analyze( IActivityMonitor monitor, Type type ) { ... }
```

- **The monitor goes from method to method**, private helpers included: a helper class that is created for one call (a
  resolver, a visitor, a state) receives it in each method, like the others.
- **Only a root of actions creates a monitor**: an entry point (`Main`, a tool's command) or an agent (below). A helper
  that creates its own monitor to call a method that wants one is the same mistake as a kept monitor: its logs are lost
  to its caller, and its errors only reach it as an exception. It takes the monitor as a parameter. A method that only
  needs the outcome of a parse uses the API that returns it (`IAnalyzer.Parse` returns the first error) rather than a
  monitor made for the occasion.
- **A callback of a framework that gives no monitor** (a `PostConfigure`, an `IXmlEncryptor` of the DataProtection)
  usually logs only a rare event: a failure, or a choice made once per process. It logs on
  `ActivityMonitor.StaticLogger` (an `IActivityLineEmitter`: lines, no groups), and a failure throws. The methods it calls
  for these lines take an `IActivityLineEmitter`, which a monitor is too. It creates a monitor only for a real activity,
  with groups worth reading.

The exceptions are the objects that *are* an activity, or the context of one:

- **An agent**: an object that runs its own activity (a loop, a channel, a daemon) creates its monitor
  (`new ActivityMonitor()`), keeps it and closes it. Nobody else uses that monitor.
- **A call context**: an object that carries the context of one call and is itself passed as a parameter
  (`ISqlCallContext.Monitor`, `CrisExecutionContext`). It travels with the call, as the monitor parameter would.
- **The run of the App builder**: `CKomposableAppBuilder` (`ICKomposableAppBuilder.Monitor`) is the context of the
  whole run, that the contributors and the `configure` function receive.

A helper that a method creates for its work (an analyzer, a resolver, a visitor) is none of these: it receives the
monitor in its methods.

The case: several engine and builder classes written with an agent received the monitor in their constructor and kept it
(the type analyzer of the configurator's catalog worker, the frontier compilation of the Cris channels, the lock and
secret resolvers of the App configuration, `PartyReader`): their methods log on a monitor that the caller can't see,
and that a second call, from another activity, would share. Others created one for each call: the XML edits of the
configurator (`XmlFile.Edit`), the reading of the key ring's secret keys (`KeyRingStore`, whose DataProtection callbacks
now log the choice of the protection on the static logger and throw on an invalid section); and its editor service kept
two of its own instead of using the monitor of the command.

## C#: a configuration model has its `[ConfigurationModel]`

**A class that implements `IConfigurationModel` is decorated with `[ConfigurationModel]`, empty when the default options
suit it.** The interface makes the model, the attribute holds its options: how the `"Defaults"` above its section complete
it (`DefaultsMode`). A configurable real object and a configurable singleton already have their own attribute.

```csharp
[ConfigurationModel( Defaults = DefaultsMode.Nearest )]
public sealed class CrisFrontierConfiguration : IConfigurationModel
```

The case: a Cris frontier is taken whole from the nearest level that writes it. The engine knew it, the model didn't say
it, so the tools completed the `"Types"` of a party with the `"ExcludedTypes"` of a `"Defaults"`.

## TypeScript: a root service depends on root services only

**An Angular service provided at the root (`@Injectable( { providedIn: 'root' } )`) injects only services that are
provided at the root.** A service that a component provides, or that a module imports with its component (a
"scoped" service), is not the root's: a root service that injects one either fails, or gets the one that someone
provides at the root to make it work, which is not the instance of the component.

When the code needs a scoped service, it is a function that takes the service as a parameter, and the component that
has the service (it injects it) calls it:

```ts
// In a component that imports NzModalModule:
readonly #modal = inject( NzModalService );
...
const folder = await pickFolderAsync( this.#modal, { title, folder: current } );
```

- **Never provide a scoped service at the root** (an `[NgProvider]` of the package) to make a root service work.
- **A function is not in an injection context**: `inject()` can't be called in it, nor in its callbacks. What it needs
  is a parameter or, for the content of a dialog, injected by the component of the content (it is created in an
  injection context).

The case: `FolderPicker`, a root service of CK.Ng.LocalFileSystemBrowser, injected the `NzModalService` of ng-zorro,
that `NzModalModule` provides to the component that imports it. Its package provided an `NzModalService` at the
root to make it work. It is now the function `pickFolderAsync( modal, options )`: the editor page gives its own modal
service, and the dialog brings its title and its footer (`*nzModalTitle`, `*nzModalFooter`), translated by its
template.
