# Migrating from explo/cris-auth to explo/uc

This guide lists what a repository (or a World) that uses the packages of the **`explo/cris-auth`** branch must change
to move to the packages of the **`explo/uc`** branch: the first steps of the Unified Configuration (see the Stack's
`.wip` epic when you have access to it). Apply [the cris-auth guide](v2026.282-to-explo-cris-auth.md) first.

Each item below has an identifier, a **Detect** step (what to search for: it is meant to be scripted), the **Do** step,
the **Behavior** and a **Check**.

## Contents

| Id | Area | Breaking? |
|---|---|---|
| [U1](#u1-the-builders-configuration-ckonfjson-the-hosts-appsettingsjson-are-projections) | The builder's configuration: the `ckonf.json` of a builder (its App or its Apps, their party, the client applications declared with their features and their type set, the configurable real objects); the hosts' `appsettings.json` are generated from it | Yes (the builders, the hosts' configuration) |
| [U3](#u3-the-client-features) | The client features: a `PartyClient` is a bag of `ClientFeature` ("TypeScript", "NgApp", "Hosting"), `IPartyClientFactory` and `TypeScriptClient` are gone | Yes (the code that builds or reads clients, the running status) |
| [U2](#u2-one-httpendpoint-per-local-party) | One HttpEndpoint per local party: `Local:HttpEndpoint` has its `Urls` (or `Kestrel`) directly, `ConfigureHttpEndpoint`, `HttpEndpointFeatureDriver.Endpoint` | Yes (the configuration of the parties, the application's configuration of the endpoint) |
| [U4](#u4-the-features-are-declared-by-their-key-allowfeatures-and-disallowfeatures-are-gone) | The features are declared by their key (`true`, the section, `false`): `AllowFeatures` and `DisallowFeatures` are gone | Yes (configuration) |
| [U5](#u5-the-feature-drivers-declare-their-feature-partyfeature) | The feature drivers declare their feature with `[PartyFeature( "Name" )]` (opt-in) or `[PartyFeature( "Name", OptOut = true )]` (the base constructor takes the service only), the client features with `[PartyClientFeature]`, the abstractions their cardinality, the maps of the tests list the generated directories | Yes (the feature drivers, the client features, the tests) |
| [U6](#u6-the-description-of-a-party-is-intrinsic) | The description of a party is intrinsic: `PartyDescriptionFeatureDriver` is gone | Yes (the tests) |
| [U7](#u7-the-keys-of-a-party-are-a-closed-set) | The keys of a party are a closed set: the settings move into their feature's section (KeyManagement, Transport, `AuthCenterRemote:Party`, the CngKeyStore and PasswordLost options) | Yes (configuration) |
| [U8](#u8-an-option-declares-its-data) | An option declares its name, opt-in or `OptOut = true` (`[PartyFeatureOption]`, `[PartyClientFeatureOption]`), reads its `IConfiguration` in its constructor, its owner holds it (`GetOption<T>`): `Initialize` and `InitializeOptions` are gone | Yes (the options, their owners) |
| [U9](#u9-the-renamed-packages-cktestingengine-cktypecache-cktypeset) | The renamed packages: the testing packages that run the engine are `CK.Testing.Engine.*`, CK.Engine.TypeCollector is CK.TypeCache (and CK.TypeSet), with their namespaces | Yes (the package references, two namespaces) |
| [U10](#u10-no-tenant-domain-is-added-at-run-time) | No tenant domain is added at run time: `AddTenantDomainAsync`, `AddPartiesAsync` and `AddedDynamicParties` leave the public API, the tenants are configured | Yes (the code that adds tenants, the tests) |
| [U11](#u11-the-mail-features-mailsender-and-mailrelay) | The mail features: "EmailSender" becomes "MailSender" (named senders per local party, the "MailKit" option), the relay "MailSender" becomes "MailRelay" (several relays, a sender each) | Yes (configuration, the sender kinds, the relay packages) |
| [U12](#u12-the-fluid-aspect-is-gone) | The Fluid aspect is gone: the engine of a template package checks its templates | Yes (the builders and tests that configure it) |
| [U13](#u13-pfeature-is-renamed-model) | "PFeature" is renamed "Model": `[IsModel]`, `[IsModelDefiner]`, `[RemoveModel]` | Yes (the `AssemblyInfo.cs` that use them) |
| [U14](#u14-the-database-is-the-sqlserver-real-object-of-ckonfjson) | The database is the "SqlServer" configurable real object of `ckonf.json` (its `"RealObjects"`, U44); the required engines are checked | Yes (the builders, the run time connection string) |
| [U15](#u15-globalization-is-configured-in-ckonfjson) | Globalization is configured in `ckonf.json` (the "Globalization" singleton, U40): the engine configurations of a `CKSetup.xml` are gone | Yes (a `CKSetup.xml` that names them) |
| [U16](#u16-the-central-configuration-of-a-solution) | The central configuration of a solution: a `ckonf.json` at the root of the repository describes its builders and the links between their parties, the builders' `ckonf.json` are generated from it | No (optional) |
| [U17](#u17-the-fleets-and-the-templates-of-parties) | The fleets and the templates of parties: `"InstanceCount"`/`"Instances"` on an App (one process per instance, `--Instance`) or on an entry of `"Parties"` (a tenant domain or a remote per instance), the `{Index}`/`{Name}` placeholders; `"MaxInstanceCount"` opens a fleet to dynamic instances, enlisted by approval, and a tenant template to run-time tenants; a local party runs in one process at a time; `ICoreKeyStore.DeleteAllKeys` | Yes (a custom `ICoreKeyStore`); behavior |
| [U18](#u18-the-configuration-levels-and-lock) | The configuration levels (`[Compile]`, `[Init]`, `[Run]`): the `[Compile]` values of a model and the values that a `"$LOCK"` in `ckonf.json` restricts to `Compile` are burnt in the generated code, not in the host's `appsettings.json` (a secret by its handle); a package restricts the values of a kind of party (`[ConfigurationLock]`: KeyManagement's `AutoTrustKey` is `Never` on an Opened remote template, checked at build time) | Behavior (an Opened remote template with another `AutoTrustKey` fails the build) |
| [U19](#u19-the-run-properties-and-the-dynamic-configuration) | The run properties: `[ConfigurationSection]` on an App singleton, `[Run]` on its properties; CK.Cris.DynamicConfiguration initializes them from the configuration and changes them by a command (CK.IO.DynamicConfiguration), CK.AppIdentity.DynamicConfiguration keeps the changes; `CrisExecutionHost.ParallelRunnerCount` is one | No (new) |
| [U20](#u20-the-secrets) | The secrets: a secret in `ckonf.json` is a handle `{ "$SECRET": "<Name>" }`, projected as is (a secret of the Compile level: its value burnt by the build); the host resolves it at start from the configuration key `Secrets:<Name>` (`#Dev/Secrets.json` in development); `[ConfigurationSecret]`, `AppConfiguration.AddSecretKey`; the "SqlServer" real object accepts a handle | No (new) |
| [U21](#u21-the-scheme-families-are-options-of-the-authcenter) | The scheme families of the AuthCenter are its options: `AuthCenterOidcOption` ("Oidc"), `AuthCenterPasskeyOption` ("Passkey"), `AuthCenterPasswordOption` ("Password": the "Basic" scheme), `AuthCenterWeakOption` ("Weak"), `IAuthCenterSchemeFamilyOption`; a scheme is available only through an enabled family and its provider; the family feature drivers, `IAuthCenterSchemeConfiguration` and `LocalAuthCenter.GetSchemeSettings` are gone | Yes (an AuthCenter references the families of its logins, a family of its own, a test that registers the family types); configuration (`"AuthCenterOidc"`/`"AuthCenterPasskey"` keys) |
| [U22](#u22-the-payload-of-the-oidc-login-provider-is-an-ioidcloginpayload) | The payload of the "Oidc" login provider implements `IOidcLoginPayload` (CK.AuthenticationInfo.Oidc, CK-Auth-Abstractions): the AuthCenter fills it without reflection and checks it when a login starts | Yes (an "Oidc" login provider of its own) |
| [U23](#u23-the-deployments) | The deployments: the folders of `Deployment/` next to the central `ckonf.json` (`#Production`, `Paris/Shop/#Staging`) are overlays of it (JSON Merge Patch, `"$BASE"`), merged in `ckonf.merged.json` by every builder run; the values per deployment (`"$PER_DEPLOYMENT"`, `[ConfigurationPerDeployment]`, the HttpEndpoint's `Urls`, the Transport's `ListeningAddress`, the address of a remote and of a link) must be written by each deployment | No (new); behavior (a deployment that inherits a value per deployment fails the build) |
| [U24](#u24-the-name-of-an-app-is-its-party-name-its-projects-carry-the-domain-of-the-solution) | The name of an App is its party name (`"$Front"`, `"Customers.$Acme"`); its `.App` and `.Host` projects are named after the domain of the solution without the optional `"GlobalDomainPrefix"` (`"Sample"`: `Auth3.Front.App`) | Yes: the projects of a central configuration are renamed (a missing project fails the build) |
| [U25](#u25-the-assets-of-the-deployments) | The assets of the deployments: `Deployment/GenerateAssets.cs` calls CK.AppDeployment, that publishes a host per deployed App (generated copies of the builder and its hosts, built for the deployment) in one asset per App (`Production-Auth3.Front.zip`; `"SingleZipAsset"`: one per deployment), with its manifest in `CK.AppHost.Published.json`; the settings are the `"Deployment"` key (`AppContexts`, `Publish`: the MSBuild properties of the publication, as-is, `Apps`: the ones of an App); a host built for a deployment has the environment of its party; the client applications are built by the publication; a published host's content root is its folder | No (new); behavior (the environment of the host and of the party are checked at start) |
| [U26](#u26-the-pre-authorized-enlistment-ticket) | The pre-authorized enlistment ticket: "Expect a party" (approval page) or `ckey ticket open` on the Authentication Center opens a one-time ticket, the party starts with it (`Local:KeyManagement:EnlistTicket`, an optional secret handle `{ "$SECRET?": "Enlist:Worker2" }`) and is trusted at once; it carries the anchor of the center | No (new) |
| [U27](#u27-the-routes-are-gone-a-system-is-a-star-around-its-authentication-center) | The routes are gone: a System is a star around its Authentication Center (a command beyond one hop goes through it); the approval page is the client application with the "Enlistment" fact, stated by the center; the pending approvals are asked through the hub; `RouteHosts` is removed (a setup error) | Yes (a `RouteHosts` configuration, the route APIs) |
| [U28](#u28-the-dataprotection-key-ring-is-in-the-store-of-the-party) | The DataProtection key ring is in the private store of the root party (`-Local/DataProtection-Keys`), encrypted by the secret `KeyRingKey`, the CNG store (the TPM), DPAPI on Windows, or nothing (a warning outside `#Dev`) | Yes (a store created before: its keys can't be opened; delete it in development) |
| [U30](#u30-a-builder-manages-an-appcontext) | A Builder manages an AppContext (its Apps and the configurable real objects that they share: one engine run): the central configuration keys the `"AppContexts"` by name (`"RootPath"`: the folder of its projects), the Builder is `{RootPath}/{Name}.Builder`, the single App is the party of the AppContext name (`"$Front"`), the Builder aspects were renamed AppContext aspects (gone since: U45), `AppBuilderConfiguration` is `AppContextConfiguration`, a deployment lists `"AppContexts"`; a host references the Builder of its AppContext (any `*.Builder`) | **Yes:** `"Builders"` becomes `"AppContexts"`, the Builders are renamed, the aspect types are renamed |
| [U29](#u29-a-section-can-be-a-configuration-model) | A section can be a configuration model: a class that implements `IConfigurationModel` (CK.Abstractions, read by CK.ConfigurationModel, U42), one per configurable type, designated by its constructor (a parameter of an aspect, an option or a client feature: `ClientFeatureDriver<T, TModel>`) or, for a feature driver, by its base class (`ApplicationIdentityFeatureDriver<TModel>`, `GetModel( party )`), read key by key along the `"Defaults"` and validated, described as a JSON Schema; "Globalization", "HttpEndpoint" (and "InProcess", "ForwardedHeaders"), "DesktopNgApp" (U31), "AuthCenter" (and "Oidc", "Passkey", "PasswordLost", "UserInvitation"), "MailSender" (and "MailKit"), the "SqlServer" real object have one; a secret read before the handles are resolved is a `ConfigurationSecretValue` | **Yes:** the Oidc schemes move to `"Oidc": { "Schemes": { ... } }`, the MailKit senders to `"MailKit": { "Senders": { ... } }`, MailKit's `"UseSsl"` is gone; behavior (the unknown keys are the reader's errors, the AuthCenter's settings are read with its `"Defaults"`, every model is validated: nested, items, entries) |
| [U31](#u31-a-host-runs-with-ckomposableapphostrun-a-package-of-the-app-can-run-it) | A host runs with `CKomposableAppHost.Run` (synchronous, the exit code), its project is `Microsoft.NET.Sdk`/`Exe`; a package of the App can run it (`IAppHostRunner`, CK.AppHost); a deployment can package an App as a desktop application (CK.Ng.AppHost.DesktopNgApp of the new repository CK-AppHost-Desktop, the "DesktopNgApp" option of a client's "NgApp") | **Yes:** `RunAsync` is gone; behavior (a host project is a plain executable) |
| [U32](#u32-a-section-is-read-only-through-its-owners-model) | A section is read only through its owner's model: the `[Compile]` values of a model are read by the build and burnt (NgApp's `RequestPath` and `DevServerPort`); a component without model has no configuration of its own (its keys are its options); the reading follows `StrictConfigurationMode` (a warning in `#Dev`); a client's `"Types"` are type names; Transport's `ListeningAddress` is keyed by transport type; KeyManagement reads its local keys on the party only (`[ConfigurationNoDefaults]`); "Metrics" (its consumers are its options) and "CrisHttpSender" are optional with a model | **Yes:** configuration (`"Hosting"`, `"Types"`, `"ListeningAddress"`, the Metrics consumers), a driver that reads its section by hand; behavior (an unknown key is an error outside `#Dev`) |
| [U33](#u33-the-architecturemd-of-a-host) | The builder writes an `architecture.md` next to each host's `appsettings.json`: the App described from its content (its projects, its type set, its configurable types by package, its aspects, its party and clients with their features, options and compile time choices; a deployed host publishes it with its deployment and its publication); `appsettings.json` has the run time keys only (`"ProjectCompileKeys"` is gone) | **Yes:** a `"ProjectCompileKeys"` root key; commit the generated files |
| [U34](#u34-the-host-sections-assembly-configurationanchor) | The host sections: a root key of an App that the code reads by hand (`"Logging"`, `"CK-Monitoring"`, a section of the application) is declared by the assembly that reads it, `[assembly: ConfigurationAnchor( "Name" )]` (a `SchemaUri`, or a model with `ConfigurationAnchor<TModel>`); the configurator warns on an undeclared root key | No (new); a warning of the configurator |
| [U35](#u35-the-typescript-client-feature) | The "TypeScript" client feature (`TypeScriptClientFeature`, CK.TypeScript): a TypeScript client declares it with the TypeScript keys of its build (`TypeScriptClientConfiguration`, all `[Compile]`); "NgApp" requires it and keeps its web build (`NgAppConfiguration`: `RequestPath`, `DevServerPort`); the engine writes the `ProjectPath` and the `Facts` of a client; `ClientInfo` and `ClientDirectory` are gone | **Yes:** configuration (the TypeScript keys of `"NgApp"` move to `"TypeScript"`), the code that reads `ClientInfo` |
| [U36](#u36-optionalalsoregistertype) | `[OptionalAlsoRegisterType<T>]` (CK.Abstractions): a type brings another one with it when it can (an excluded target is not added, the target keeps its optionality) | No (new) |
| [U37](#u37-the-poco-union-types-are-gone) | The Poco union types (`[UnionType]`, `IUnionPocoType`, `PocoTypeKind.UnionType`) are removed: never used | Yes |
| [U38](#u38-ipocodirectory-is-gone-the-poco-type-system-describes-the-families) | The setup time `IPocoDirectory` is removed: the Poco type system describes the families, `PocoStubs` gives the stub classes (code generators only) | Yes |
| [U39](#u39-the-poco-type-system-is-built-and-locked-before-the-code-generation-ckpocoengine-ckenginecore) | The Poco type system is the package CK.Poco.Engine, locked before the code generation; the engine scopes are in CK.Engine.Core; `[RegisterPocoType]` and `[ExternalName]` move to CK.Abstractions (code generators only) | Behavior |
| [U40](#u40-the-app-aspects-are-gone-the-singletons-of-an-app-globalization-is-one) | The App aspects are gone (`[AppAspect]`, `[AppAspectOption]`, `IAppAspectApply`, the `"Aspects"` of an App); the singletons of an App (`[ConfigurationSection]`) are configured in its `"Singletons"`; Globalization is the "Globalization" singleton (`GlobalizationConfiguration`, `ILocalePackageAttribute`, `[LocalePackage]`: the new package CK.Globalization.Abstractions, CK.Globalization.StObj is retired); the engine run receives the configuration of the AppContext (`RunAsync( ..., IConfiguration? )`), a handler reads a singleton with `AppGenContext.TryReadConfiguration` | **Yes:** the package reference, configuration (`"Singletons"`); behavior (Globalization applies in every App that references it) |
| [U41](#u41-the-engine-run-is-never-skipped-the-legacy-aspects-are-created-in-the-run) | The engine run is never skipped: `EngineConfiguration.ForceRun`, `IStObjEngineConfigureContext.CanSkipRun`, `IStObjEngineAspect.OnSkippedRun`, `RunStatus.Skipped` are gone; the legacy aspects are created in the run (`LegacyEngineConfiguration`: a `GenContext` handler can add one) | **Yes:** the code that names them; behavior (the engine and the database setup always run) |
| [U42](#u42-iconfigurationmodel-is-the-only-marker-of-a-configuration-model) | `IConfigurationModel` is the only marker of a configuration model (`[ConfigurationModel]` is gone, `Validate` is optional); the keys of a model include its inherited properties; a model is its own model (`ConfigurationOwner.TryGet`); a real object is configurable only as its own model | **Yes:** the models; behavior (the inherited keys are read) |
| [U43](#u43-a-singletons-section-is-singletonsname-at-run-time-too) | A singleton's section is `"Singletons:Name"` at run time too: the App builder writes the `"Singletons"` of an App as is in the host's `appsettings.json` (no projection to the root), a run-time reader reads `"Singletons:Name"`, a run property's path is `"Singletons:Name:Property"`; `ConfigurationRunProperty.ConfigurationPath` is gone | **Yes:** a reader of a singleton's section, a run property's path; configuration (the hosts' `appsettings.json`) |
| [U44](#u44-the-configurable-real-objects-configurablerealobject-the-realobjects-of-an-appcontext) | The configurable real objects: a real object that is its own configuration model declares `[ConfigurableRealObject( "Name" )]` (CK.Abstractions); it is configured in the `"RealObjects"` of its AppContext, at the same path in the hosts (`"RealObjects:Name"`), and gets its start values from the host's configuration before any `ConfigureServices`; `IConfigurationSectionAttribute`; `GenContext.TryReadConfiguration` reads it | No (new) |
| [U45](#u45-the-appcontext-aspects-are-gone-the-database-is-the-sqlserver-real-object) | The AppContext aspects are gone (`[AppContextAspect]`, `[AppContextAspectOption]`, `IAppContextAspectApply`, `AppBuilderContext.Aspects`/`TryResolveSecret`, `ProjectValue( path, value, origin )`, the `"Aspects"` of an AppContext); the database is the "SqlServer" real object (`SqlServerConfiguration`; `SqlServerAspect` is gone): `"RealObjects": { "SqlServer" }`, `"RealObjects:SqlServer"` in the hosts | **Yes:** configuration (`"Aspects"`, the host path of the connection string), an AppContext aspect of its own |
| [U46](#u46-gencontexttryreadbuildconfiguration-the-whole-model-of-a-real-object-at-build-time) | `GenContext.TryReadBuildConfiguration`: the whole model of a configurable real object for an action at build time, its secrets resolved (burnt, development, never in the build of a deployment); `GenContext.IsDeploymentBuild`; `CKEngine.RunAsync( ..., developmentSecrets, isDeploymentBuild )` | No (new) |
| [U47](#u47-typeactivation-is-gone-a-configurable-type-is-opt-in-or-opt-out-with-optout--true) | `TypeActivation` is gone: a party feature and an option are opt-in, or opt-out with `OptOut = true` (`[PartyFeature]`, `[PartyFeatureOption]`, `[PartyClientFeatureOption]`), a client feature is always opt-in; `IConfigurableTypeAttribute.OptOut`, `PartyComponentInfo.OptOut`, `PartyComponentOptionInfo.OptOut`, `ApplicationIdentityFeatureDriver.OptOut`; the singletons and the configurable real objects have no activation (`ConfigurableTypePresence.CheckWithoutActivation`: `false` is an error) | **Yes:** the declarations, a reader of `Activation`; behavior (no component is always there) |
| [U48](#u48-the-options-of-the-authcenter-are-opt-in) | The options of the AuthCenter are opt-in: "Password", "Passkey", "Oidc", "Weak", "PasswordLost" and "UserInvitation" are enabled only when its configuration lists them; `AuthCenterApplicationTestingExtensions.DefaultIdentity` declares "Password" and "Weak" | **Yes:** configuration (an AuthCenter that doesn't list them has no login) |

## U1. The builder's configuration: `ckonf.json` (the hosts' `appsettings.json` are projections)

A builder ("XXX.Builder", run by `CKomposableAppBuilder` of CK.AppBuilder) can have a `ckonf.json`: the configuration of
what it builds in one engine run, its **App** (or its **Apps**: an App is an "X.App"/"X.Host" pair, one process, its
root party and its tenants) with the configuration of its host, and the **configurable real objects** that its Apps
share (the database: U14, U44). The engine
configuration is deduced from it (an App is a BinPath of the engine), and the `appsettings.json` of each host is
generated from it. It is the first step of the Unified Configuration. A builder without `ckonf.json` works as before (its
`CKSetup.xml`), but the help that added the client applications to the host's `appsettings.json` (M14 of the cris-auth
guide) is gone: migrate.

**Detect:** a "XXX.Builder" project without `ckonf.json`; a `CKSetup.xml` with `<BinPaths>`, `<TypeScript>` or
`<Globalization>`; a builder `Program.cs` that configures the engine (`EnsureDefaultTypeScriptAspectConfiguration`,
`EnsureAspect<...>`).

**Do:**

1. **Create `ckonf.json` in the builder project.** A Builder manages an AppContext (U30), named after it
   ("Front.Builder" manages the AppContext "Front"). Its single App, `"App": { ... }`, is its party: "$Front" (the name
   of an App is its party name; `"Name"` departs from it). An AppContext of several Apps (sharing their configurable real
   objects: one database) lists them, `"Apps": [ { "Name": "$Back1", ... }, { "Name": "$Back2", ... } ]`
   (CK-Sample-MultiBinPath); `"App"` and `"Apps"` together are an error, the names are unique. The projects of an App
   are named after it without the `$`: the App "$Front" is the "../Front.App" project (its bin folder is the Builder's:
   `bin/{Configuration}/{TargetFramework}`; its engine BinPath is "Front") and the "../Front.Host" project. `"AppProject"` and `"HostProject"` (relative to the `ckonf.json` folder) depart from this
   convention; a path that leaves the solution's folder is an error. The content of the App is the host's
   `appsettings.json` (move it, with its comments) **without its `"CK-AppIdentity"` level**: the keys of the party
   (`FullName`, `Local`, `Parties`, `Defaults`, `DomainName`, `PartyName`, `EnvironmentName`, `StoreRootPath`,
   `TrashBinRetention`, `StrictConfigurationMode`) are directly in the App, next to the other sections of the host
   (`Logging`, `CK-Monitoring`...); the features are declared by their key (U4). Plus the compile time keys below:

   ```jsonc
   // Front.Builder/ckonf.json
   {
     "App": {
       "FullName": "Sample/Auth3/$Front/#Dev",
       "Local": {
         "HttpEndpoint": { "Urls": "http://localhost:5300" },
         "PartyClient": {
           "App": { "TypeScript": true, "NgApp": { "RequestPath": "/", "DevServerPort": 4200 }, "Hosting": true },
           "MiniApp": {
             "Types": [
               "CK.Ng.Cris.AspNet.CrisAspNetPackage, CK.Ng.Cris.AspNet",
               "CK.Sample.Front.IFrontInfoQCommand, Front.App",
               "CK.TypeScript.TypeScriptClientFeature, CK.TypeScript",
               "CK.TS.Angular.NgAppClientFeature, CK.TS.Angular",
               "CK.TypeScript.HostingClientFeature, CK.TS.AspNet.Clients"
             ],
             "TypeScript": true, "NgApp": { "DevServerPort": 4201 },
             "Hosting": true
           }
         }
       },
       "Parties": [ { "PartyName": "$Auth3", "AuthCenterRemote": true, "Address": "tcp:127.0.0.1:37300" } ],
       "Logging": { "LogLevel": { "Default": "Warning" } }
     }
   }
   ```

   The root of `ckonf.json` has `"App"` (or `"Apps"`) and `"RealObjects"` (see step 3); any other key is an error. A solution of several builders can describe them in one central
   configuration instead (U16).

2. **Move the client applications into their declaration.** A client is a bag of client features. A
   `<TypeScript Name="X" ...>` of the BinPath (a client application served by its host) becomes the declared client
   `"Local:PartyClient:X"` with:
   - **its type set:** the `Types` and `ExcludedTypes` of the `<TypeScript>` become the `"Types"` and `"ExcludedTypes"` of
     the client (a type is its assembly qualified name; the TypeScript settings of a type go to the `"Types"` of
     `"TypeScript"`, below: U32). **The types drive:** a client with `"Types"` is restricted to them and to what
     they require, and a key doesn't bring its type in: such a client also lists its client features,
     `"CK.TypeScript.TypeScriptClientFeature, CK.TypeScript"` for `"TypeScript"`,
     `"CK.TS.Angular.NgAppClientFeature, CK.TS.Angular"` for `"NgApp"` and
     `"CK.TypeScript.HostingClientFeature, CK.TS.AspNet.Clients"` for `"Hosting"` (otherwise the build fails: the key names a
     type that is not a member of the set). The TypeScript engine reads the computed set: its TypeScript packages (the
     listed ones and what they require) and the Pocos it lists; the other listed types (the client features) are not
     TypeScript types. A client without `"Types"` has all the types of its App;
   - **its TypeScript, `"TypeScript"`** (the "ck-gen" folder of the client, CK.TypeScript: U35): the other attributes of
     the `<TypeScript>` become the keys of its model (`TypeScriptClientConfiguration`, all `[Compile]`: U18):
     `TargetProjectPath`, `DefaultTypeScriptVersion`, `IntegrationMode`, `InstallYarn`, `GitIgnoreCKGenFolder`,
     `AutoInstallJest`, `EnableTSProjectReferences`, `DefaultCulture`, `ActiveCultures` (a string or an array),
     `TypeFilterName`, the list `Barrels` and the TypeScript settings of types
     (`"Types": [ { "Name": "...", "TypeName": "..." } ]`). Without any of them: `"TypeScript": true` (an empty object
     `{}` is no declaration);
   - **its framework, `"NgApp"`** (an Angular application, CK.TS.Angular; it requires `"TypeScript"`): its web build, its
     model `NgAppConfiguration` (`[Compile]`). `Kind="DefaultApp"` becomes `"RequestPath": "/"` (an `App` needs nothing:
     its request path is `/{kebab-name}`, `"RequestPath"` sets another one), `DevServerPort` its `"DevServerPort"`.
     A client that declares `"NgApp"` without `"TypeScript"` is a build error;
   - **its hosting, `"Hosting"`** (CK.TS.AspNet.Clients): the client is served by its party. `UseDist="true"` becomes its
     `"UseDist": true` (a run time key); the options of the client move into it: `"Hosting": { "StaticFiles": { ... } }`.
     Without them: `"Hosting": true`.

   Any other key of a client is an error. A client that no build feature handles (no `"TypeScript"`) is a build error. Two
   clients at the same request path are an error.

   A local party can have a type set too, in its `Local` (`Parties[i]:Local` for a tenant domain): `"Types"` and
   `"ExcludedTypes"`, compile time keys. Its exclusions apply to its clients (a client that adds a type that its party
   excludes is an error); its additions are added to the App.

3. **Move the other BinPath settings:**
   - `<Globalization ActiveCultures="fr, en" />` becomes the "Globalization" singleton of the App:
     `"Singletons": { "Globalization": { "ActiveCultures": "fr, en" } }` (or an array of culture names, U40). The
     configurable real objects (the database: U14) are keyed by their name in the `"RealObjects"` at the root of
     `ckonf.json`, shared by the Apps (U44); a key that no App holds is a build error;
   - the `Types` (with their `Kind`), `ExcludedTypes`, `Assemblies`, `DiscoverAssembliesFromPath`, `CompileOption`,
     `GenerateSourceFiles` of a `<BinPath>` become keys of the App (`"Types": [ { "Name": "...", "Kind": "IsScoped" } ]`).

4. **Trim the `CKSetup.xml`:** it may keep only the aspects that are not deduced yet (the database: `Setupable`,
   `SqlSetup` with its `DefaultDatabaseConnectionString`, `Fluid`...) and the global options. A `<BinPaths>` in it is an
   error; the `TypeScript` and `Globalization` aspects are deduced (remove them). A `CKSetup.xml` left without aspect is
   deleted.

5. **Simplify the builder's `Program.cs`:** what it configured is in the `ckonf.json` (a configuration of the database
   aspect in code can stay):

   ```csharp
   return await CK.Setup.CKomposableAppBuilder.RunAsync();
   ```

6. **Run the builder** (build the builder project): it writes the host's `appsettings.json`. **Commit it**, with the
   `ckonf.json`.

**Behavior:**
- **The host's `appsettings.json` is generated:** its first line is `// Generated from Front.Builder/ckonf.json: do not
  edit.`, it is written when it changes, without the comments (they are in the `ckonf.json`) and without the compile
  time keys (the type sets, the `[Compile]` values of the models: "TypeScript"'s and "NgApp"'s, burnt in the generated
  code, U18; the App keys, its `Name`; the `"Singletons"` are written as is, U43; a feature whose keys are all compile time is written `true`). **The keys of the party are in its
  `"CK-AppIdentity"` section** (first), the other keys of the App follow as they are: the run time configuration is the
  one of the cris-auth guide (the user-secrets and the environment variables keep their `CK-AppIdentity:...` keys). Edit
  the `ckonf.json`, never the projection. The compile time choices are described next to it, in the host's
  `architecture.md` (U33).
- **The configuration is checked at build time:** the party of each App is validated when the builder runs (an
  invalid configuration fails the build), the keys and the App names are case insensitive (`Back1` and `back1` is a
  duplicate: an error),
  an unknown key of the root is an error, and a key named `CK-AppIdentity` in an App that has a party is an error (it is
  the section of the projection: the old `"CK-AppIdentity": { ... }` level must be removed).
- **The order of the Apps means nothing:** the engine receives them sorted by name.
- **The builder needs no new package:** the engines that deduce the configuration are the ones the builders already
  reference (`CK.AppIdentity.Engine`, M30 of the cris-auth guide; `CK.TS.Angular.Engine` for the "NgApp" clients, that
  brings `CK.TypeScript.Engine` for the "TypeScript" ones; `CK.Globalization.Engine`), in their versions of the `explo/uc` branch.

**Check:** the builder's log has "Reading '.../ckonf.json'." and "written from 'ckonf.json'"; the host's
`appsettings.json` starts with the "Generated" line; the generated code (`$StObjGen`) and the `ck-gen` of the client
applications are unchanged by the migration. CK-Sample-AspNetAuth (five builders, through its central configuration:
U16), CK-Sample-MultiBinPath (two Apps in one builder), the samples of CK-Ng-Admin, CK-Ng-User-UserProfile, CK-Ng-Zorro-Contrib and
CK-Observable-Domain are migrated this way.

## U2. One HttpEndpoint per local party

A local party has one HTTP endpoint: one origin (its public URL), one pipeline. The named endpoints of
`Local:HttpEndpoint` are gone: its `Urls` (or its `Kestrel` section) and its options are directly in it. Several listening
addresses don't need several endpoints: `Urls` takes several (separated by `;`, or an array), a `Kestrel` section
several Kestrel endpoints.

**Detect:** a `"HttpEndpoint": { "<Name>": { ... } }` in a `ckonf.json`, an `appsettings.json` or a test
configuration (a key `Local:HttpEndpoint:<Name>:Urls`, `Local:HttpEndpoint:<Name>:Kestrel`,
`Local:HttpEndpoint:<Name>:ForwardedHeaders`...); a call to `AddHttpEndpoint`; a use of `HttpEndpointFeatureDriver.Endpoints`,
`RunningHttpEndpoint.Name` or `AspNetServerTestHelperExtensions.EndpointName` (CK.Testing.AspNetServer); a script that
reads the `Http` section of a `DevRunningStatus.json` as an array.

**Do:**

1. **Remove the endpoint level** of `Local:HttpEndpoint` (in the `ckonf.json` of a builder: the `appsettings.json` of the
   host is regenerated, see U1):

   ```jsonc
   // Before.
   "HttpEndpoint": { "Main": { "Urls": "http://localhost:5300", "ForwardedHeaders": { "KnownProxies": "10.0.0.12" } } }
   // After.
   "HttpEndpoint": { "Urls": "http://localhost:5300", "ForwardedHeaders": { "KnownProxies": "10.0.0.12" } }
   ```

   The keys of a test configuration follow: `Local:HttpEndpoint:Main:Urls` becomes `Local:HttpEndpoint:Urls`.
2. **Replace `AddHttpEndpoint( name, configure )`** by `HttpEndpointHostApplicationBuilderExtensions.ConfigureHttpEndpoint( configure )`
   (namespace `Microsoft.Extensions.Hosting`, package CK.AppIdentity.HttpEndpoint):

   ```csharp
   builder.ConfigureHttpEndpoint( web => web.AppendApplicationBuilder( app => app.UseMiddleware<MyMiddleware>() ) );
   ```

   It can be called more than once: the configurations apply in their order, after the contributions of the packages.
   A call without configuration is removed.
3. **Replace `HttpEndpointFeatureDriver.Endpoints`** (a list) by `HttpEndpointFeatureDriver.Endpoint`: the
   `RunningHttpEndpoint` (its `Application`, `Urls` and `DefaultUrl`; it has no `Name` any more), null when it is not
   running. `AspNetServerTestHelperExtensions.EndpointName` is removed: `CreateRunningAspNetServerAsync` sets
   `Local:HttpEndpoint:Urls` to `http://127.0.0.1:0` unless `Urls` or `Kestrel` is configured.
4. **A script that reads the running status** (`#Dev/Store/.../DevRunningStatus.json`) reads `Http` as an object:
   `{ "Urls": [...], "DefaultUrl": "..." }` (null when the endpoint is not running). The `#Dev/Start.ps1` of
   CK.AppIdentity.Hosting does.

**Behavior:**
- A `Local:HttpEndpoint` without `Urls` nor `Kestrel` (or with both) fails the start of the party; a child section that
  has `Urls` or `Kestrel` is reported as a named endpoint ("the endpoint level is removed: move its content into
  Local:HttpEndpoint").
- The options of the endpoint (`ForwardedHeaders`) are the party's: their messages name `Local:HttpEndpoint:<Option>`.
- An `HttpEndpointOption` (a package's option) reads its own section in its constructor (U8).
- Only the root party has an endpoint, as before.

**Check:** no `HttpEndpoint` section has a named child, no `AddHttpEndpoint` nor `Endpoints` is left, and the party
answers on its `Urls`. CK-Sample-AspNetAuth, CK-Sample-MultiBinPath and the samples of CK-Ng-Admin, CK-Ng-User-UserProfile,
CK-Ng-Zorro-Contrib and CK-Observable-Domain are migrated this way.

## U3. The client features

A client of a party is a bag of client features, as a party is a bag of features: what it is comes from its features,
not from its type. The configuration side is in U1 (step 2); this item is about the code.

**Detect:** a use of `IPartyClientFactory`, of a class that specializes `PartyClient`, of `PartyClient.Options` or
`PartyClient.InitializeOptions`, of `TypeScriptClient`, `TypeScriptClientFactory` or `TypeScriptClientOption`, of
`ClientInfo` or `ClientDirectory`, of `TypeScriptBinPathAspectConfiguration.UseDist`, or of the `Kind` of the `Clients`
section of a `DevRunningStatus.json`.

**Do:**

1. **A kind of client becomes a client feature:** a class that specializes `ClientFeature` (CK.AppIdentity.PartyClient)
   and declares its name (the key of its section in the client) with `[PartyClientFeature( "XXX" )]` (see U5: a client
   feature is always opt-in), and its driver, a
   `ClientFeatureDriver<XXXClientFeature>` that creates it (`Create( monitor, client, configuration )`, the
   `configuration` being the section of the feature) instead of an `IPartyClientFactory`. Its requirements are
   `[Requires<T>]` on the class: a feature of the party (`[Requires<HttpEndpointFeatureDriver>]`, instead of
   `RequiredFeatures`) or an abstraction implemented by another feature of the client (an interface that extends
   `IPartyComponentAbstraction`, `IWebAppBuild` for instance). Its description: override
   `ClientFeature.ContributeDescription( builder )` (`builder.RequestPath`, `builder.AddFacts`) instead of
   `PartyClient.Description`.
2. **`PartyClient` is a container:** read a client's features with `PartyClient.Features` or `GetFeature<T>()` (a
   feature type or an abstraction): `client.GetFeature<HostingClientFeature>()` instead of a cast to `TypeScriptClient`.
3. **The options of a client are the options of a client feature:** an option is an `IPartyComponentOption<TFeature>`
   (`[PartyClientFeatureOption]`, see U8), selected from the section of the feature and created with it: `ClientFeature.Options`,
   `ClientFeature.GetOption<T>()`. An option reads its configuration in its constructor (U8). `TypeScriptClientOption`
   becomes `HostingClientOption`, and `StaticFilesOption` is an option of the "Hosting" feature.
4. **`TypeScriptClient` becomes three features:** `TypeScriptClientFeature` (CK.TypeScript, "TypeScript": `ProjectPath`,
   `TypeFilterName`, `Facts`, see U35), `NgAppClientFeature` (CK.TS.Angular, "NgApp": the web build `IWebAppBuild`, its
   `ProjectPath`, `OutputPath`, `RequestPath` and `DevServerPort`) and `HostingClientFeature` (CK.TS.AspNet.Clients,
   "Hosting": `Name`, `RequestPath`, `DevServerPort`, `UseDist`, `StaticFiles`, `Build`). `ClientInfo` and the
   `ClientDirectory` are gone (U35): the request path and the dev server port of a client are its web build's
   (`IWebAppBuild.RequestPath`, `IWebAppBuild.DevServerPort`), its facts the "TypeScript" feature's. `UseDist` is the run
   time key `"Hosting:UseDist"` (Hosting's model, `HostingConfiguration`); `TypeScriptBinPathAspectConfiguration.UseDist`
   is gone. `TypeScriptBinPathAspectConfiguration.RequestPath` can be set (it sets the `Kind`).
5. **A script that reads the running status:** the `Clients` section has no `Kind`: the default client application is
   the one whose `RequestPath` is `/`.

**Behavior:**
- A party component (`IPartyComponent`) is a resource group (`IResourceGroup`): the topology attributes declare its
  requirements. The engine generates the `PartyComponentDirectory` (CK.AppIdentity): their requirements, their
  abstractions and their order. A requirement that is neither a party component nor an abstraction is an engine error.
- At start, the "PartyClient" feature checks the features of each client: a key that is no feature (nor its type set), a
  client without feature, a missing requirement, two implementations of a unique abstraction are errors. A feature is
  declared by its section or by `true`.

**Check:** no `IPartyClientFactory`, `TypeScriptClient`, `TypeScriptClientOption` nor `ClientInfo` is left, and the
clients start. CK-TypeScript (`TypeScriptClientFeature`), CK-TS-AspNet (`HostingClientFeature`), CK-TS-Angular
(`NgAppClientFeature`) and the tests of CK-AppIdentity are migrated this way.

## U4. The features are declared by their key (`AllowFeatures` and `DisallowFeatures` are gone)

A party declares a feature by its key: `true` or the feature's section declares it, `false` turns off a feature that is
allowed by default. The declarations are looked up in the party's own keys, then in the `"Defaults"` above it: the
nearest level wins.

**Detect:** `AllowFeatures` or `DisallowFeatures` in a `ckonf.json`, an `appsettings.json` (a projection: regenerate it,
see U1) or a test configuration (`c["Local:AllowFeatures"]`, `c["Parties:0:AllowFeatures"]`,
`c["Defaults:DisallowFeatures"]`...).

**Do:**

1. **Each name of `AllowFeatures` becomes its key, `true`**, unless the party already has the feature's section (the
   section declares it: only remove the name). Each name of `DisallowFeatures` becomes its key, `false`. A comma-separated
   string or an array gives several keys. The names don't change: on a remote, the asymmetric features keep their
   "XXXRemote" name. From CK-Sample-AspNetAuth:

   ```jsonc
   // Before.
   "Local": { "AllowFeatures": "HttpEndpoint", "HttpEndpoint": { "Urls": "http://localhost:5300" } },
   "Parties": [ { "PartyName": "$Auth3", "AllowFeatures": "AuthCenterRemote", "Address": "tcp:127.0.0.1:37300" } ]
   // After.
   "Local": { "HttpEndpoint": { "Urls": "http://localhost:5300" } },
   "Parties": [ { "PartyName": "$Auth3", "AuthCenterRemote": true, "Address": "tcp:127.0.0.1:37300" } ]
   ```

2. **In a test configuration**, a `true` that the test then completes with settings is a conflict (a configuration key
   can't have a value and children): `c["Local:AuthCenter"] = "true"` followed by
   `c["Local:AuthCenter:CriticalLifetimes:Basic"] = "00:05:00"` throws "Unable to set ... since 'Local:AuthCenter' above
   has value 'true'". Write only the settings (the section declares the feature), or clear the value first:
   `c["Local:AuthCenter"] = null;`.

**Behavior:**
- A key whose value is `true` or `false` and that names no feature of the application is reported: a warning, an error
  in `StrictConfigurationMode` (a typo could leave a feature allowed by default on). Every key of a party is now checked
  (U7).
- On a remote, the key of the Local side of an asymmetric feature ("AuthCenter") is an error, unless it is `false`: a
  remote declares "AuthCenterRemote". A local party can declare "XXXRemote" (the Remote side, for the remotes added
  later).
- The declarations follow whether the feature is opt-in or opt-out (U5, U47): `false` turns an opt-out feature (or
  option) off; a redundant `true` (on an opt-out one) or `false` (on an opt-in one) is a warning. A client feature is
  always opt-in: a client has it only when it declares it.
- **The types drive:** a key that declares a feature, a client feature or an option of a feature's section (`true` or a
  section) must name a member of the type set of its party (of its local party for a remote) or of its client. A
  party or a client without `"Types"` has all the types of its App: only a restricted set (with `"Types"`) can make it
  fail. It is a build error (the engine checks the projection of the party) and a start error; `false` is fine.
- Declaring a client (`Local:PartyClient:X`) declares the "PartyClient" feature.

**Check:** no `AllowFeatures` nor `DisallowFeatures` is left and the parties start without "names no feature" warnings.
CK-Sample-AspNetAuth, CK-AspNet, CK-AppIdentity-Transport and CK-Mailer are migrated this way.

## U5. The feature drivers declare their feature: `[PartyFeature]`

The name of a feature, whether it is opt-out and the side of an asymmetric feature are declared by an attribute on each
concrete driver and read by the engine (in the generated `PartyComponentDirectory`, CK.AppIdentity): the constructor
arguments of `ApplicationIdentityFeatureDriver` are gone. A feature driver, a client feature and an option are
**configurable types** (`IConfigurableTypeAttribute`, CK.AppBuilder.Abstractions): the configuration names them (the
key of their section) and switches them; the name is explicit, it doesn't come from the type name.

**Detect:** a concrete class that specializes `ApplicationIdentityFeatureDriver` or `ApplicationIdentityStaticFeatureDriver`
(directly or not: every concrete driver), a concrete class that specializes `ClientFeature` (U3); a call to
`base( s, ... )` with more than the service; `ClientFeature.GetFeatureName`; an interface that extends
`IPartyComponentAbstraction`; a test that builds a map with `Types.Add( typeof( ApplicationIdentityService ), ... )`
or that registers feature drivers by hand (`services.AddSingleton<XXXFeatureDriver>()`).

**Do:**

1. **Every concrete feature driver declares its feature:** `[PartyFeature( "Name" )]` or
   `[PartyFeature( "Name", OptOut = true )]` (CK.AppBuilder.Abstractions, namespace `CK.AppIdentity`; CK.AppIdentity
   brings the package). The attribute is not inherited: each concrete driver has its own,
   a driver without it is an engine error. The base constructor takes the service only: `base( s )`.
   - **The name** is the key of the feature in a party: keep the former name, the type name without its "FeatureDriver"
     suffix (`HttpEndpointFeatureDriver` is `"HttpEndpoint"`).
   - **Opt-in or opt-out** replaces `isAllowedByDefault`: nothing, opt-in (was `false` or nothing: a party has the
     feature only when it declares it), or `OptOut = true` (was `true`: a party has it unless it says `false`). From
     CK.AppIdentity.KeyManagement:

     ```csharp
     [PartyFeature( "KeyManagement", OptOut = true )]
     public partial class KeyManagementFeatureDriver : ApplicationIdentityFeatureDriver<KeyManagementConfiguration>
     {
         public KeyManagementFeatureDriver( ApplicationIdentityService s, IDataProtectionProvider protectorProvider, ICoreKeyStore keyStore )
             : base( s )
     ```

     Its feature has a configuration model: its driver specializes `ApplicationIdentityFeatureDriver<TModel>` (U29). A
     driver without model specializes `ApplicationIdentityFeatureDriver` (or `ApplicationIdentityStaticFeatureDriver`).
   - **An asymmetric feature** (`base( s, "AuthCenter" )`): the feature name and the side on each driver, and **the Local
     side requires the Remote side** (its package references the Remote side's package; from
     CK.AppIdentity.AuthCenter.Local and .Remote). The configuration name of the Remote side is the feature name followed
     by "Remote" ("AuthCenterRemote"), computed by the attribute; the two sides agree on `OptOut`:

     ```csharp
     [PartyFeature( AuthCenterFeature.Name, Side = FeatureSide.Local )]
     [Requires<RemoteAuthCenterFeatureDriver>]
     public sealed class LocalAuthCenterFeatureDriver : ApplicationIdentityFeatureDriver<AuthCenterConfiguration>

     [PartyFeature( AuthCenterFeature.Name, Side = FeatureSide.Remote )]
     public sealed class RemoteAuthCenterFeatureDriver : ApplicationIdentityFeatureDriver
     ```

     A driver common to the two sides is an abstract base class (it has no attribute); consider first a static helper
     that both sides call.
2. **Every concrete client feature declares its name:** `[PartyClientFeature( "Name" )]`
   (CK.AppIdentity.PartyClient; a client feature is always opt-in: a client has it only when it declares it). From
   CK.TS.Angular:

   ```csharp
   [PartyClientFeature( "NgApp" )]
   [Requires<TypeScriptClientFeature>]
   public sealed class NgAppClientFeature : ClientFeature, ITypeScriptFramework, IWebAppBuild
   ```

   `ClientFeature.Name` is available once the feature is created.
3. **A party component abstraction declares its cardinality:** an interface that extends `IPartyComponentAbstraction`
   carries `[IsSingle]` (at most one implementation in a party or a client) or `[IsMultiple]` (namespace `CK.Core`).
4. **The tests:**
   - a test that builds a map and lists its types adds the generated directories, `typeof( PartyComponentDirectory )`
     (and `typeof( PartyComponentOptionDirectory )` when options are used), and both sides of an asymmetric feature
     (`RemoteAuthCenterFeatureDriver` with `LocalAuthCenterFeatureDriver`);
   - a test that assembles its services without the engine uses CK.Testing.AppIdentity (CK-AppIdentity, `explo/uc`
     versions): `services.AddApplicationIdentityForTests( configuration, drivers, otherComponents )`, or
     `services.AddPartyComponentDirectory( otherComponents )` once its drivers are registered, and
     `services.AddPartyComponentOptions( optionTypes )` for the options (U8).

**Behavior:**
- A name is made of letters, digits and dots, starting with a letter (no `_`), and is unique in its scope: among the
  feature drivers (the keys of a party, the "XXXRemote" ones included) and among the client features (the keys of a
  client); a party feature and a client feature can have the same name. The engine reports a duplicate, a missing
  attribute, an attribute on a type that is not a concrete package.
- The two sides of an asymmetric feature agree on `OptOut`.
- **The scopes are checked at build time and at start:** the features a local party has (its declared ones and the opt-out
  ones that are not turned off) and the features of each client (the same, with the features of its party as
  its outer scope): a required feature (`[Requires<T>]`) or abstraction must be there, a single abstraction (`[IsSingle]`)
  is implemented at most once. The uniqueness is the one of what is declared, not of what is available: a client that
  declares two `IWebAppBuild` is an error, a client that can have both is fine. A party that declares a feature that
  requires another one must declare it too (it was only seen when a client required it).
- Opt-in is also the optionality of the package (`IsOptional`): the engines that process a type set apply it
  (the ResourceSpace keeps an optional package only when something requires it). A type set that nothing restricts has
  all the types of its App, the opt-in drivers too: a party has an opt-in feature when it declares it.
- A driver whose type is not in the `PartyComponentDirectory` throws at construction ("is not a party component of the
  application"); a service without the directory throws "No PartyComponentDirectory".
- An abstraction without `[IsSingle]` nor `[IsMultiple]` is an engine error, as a requirement that is neither a party
  component nor an abstraction (the Local side of an asymmetric feature without its Remote side, for instance).

**Check:** every concrete feature driver has its `[PartyFeature]` and every concrete client feature its
`[PartyClientFeature]`, no `base( s, ... )` with more than the service is left, the engine runs and the parties start.
CK-AspNet, CK-AppIdentity-Transport, CK-Mailer, CK-Cris, CK-Metrics, CK-Object-Mixer, CK-TS-AspNet and CK-TS-Angular are
migrated this way.

## U6. The description of a party is intrinsic

The description of a party (its public URL, its client applications...) is computed by the
`ApplicationIdentityService` itself, after the feature drivers have set the parties up: it is not a feature any more.

**Detect:** `PartyDescriptionFeatureDriver` (a test that lists it in its types or registers it); a `"PartyDescription"`
key in a configuration.

**Do:** remove them. A driver contributes to the descriptions as before (`ContributeDescription`,
`ContributeDerivedDescription`, `OnDescriptionChangedAsync`).

**Behavior:** every party is described; `PublicUrl` is a key of the local party (U7).

**Check:** no `PartyDescriptionFeatureDriver` is left. CK-AspNet and CK-AppIdentity-Transport are migrated this way.

## U7. The keys of a party are a closed set

The keys of a party are its own keys or features (`true`, `false` or the feature's section). The settings of a feature
are in its section, and what a package adds to a feature is an option of the feature (U8), in its section too.

**Detect:** in a `ckonf.json`, an `appsettings.json` (a projection: regenerate it) or a test configuration, the keys of the
table below directly in a `Local`, a remote (`Parties[i]`) or a `"Defaults"`.

**Do:** move them.

| Before | After |
|---|---|
| `RecoveryPublicKey`, `OperationalKeyDays`, `MaxSignatureDays`, `KeyRotationDays`, `TrustAnchors` (a `Local`) | `"KeyManagement": { ... }` |
| `AutoTrustKey`, `MaxClockOffset` (a remote, a `"Defaults"`) | `"KeyManagement": { ... }` |
| `ListeningAddress`, `ListeningTypes`, `NegotiationTimeout`, `AlwaysListening`, `DisallowEviction` | `"Transport": { ... }` |
| `AuthCenterParty` (a `Local`) | `"AuthCenterRemote": { "Party": "..." }` |
| `CoreKeyStore:CngProvider`, `CoreKeyStore:AllowFallback`, `CoreKeyStore:MachineWide` (CK.AppIdentity.KeyManagement.Cng) | `"KeyManagement": { "CngKeyStore": { "Provider": "...", "AllowFallback": ..., "MachineWide": ... } }` |
| `PasswordLostTokenLifetime` (a `Local`, CK.UserProfile.UserPassword.Lost) | `"AuthCenter": { "PasswordLost": { "TokenLifetime": "02:00:00" } }` |

`RouteHosts` is gone (U27). From CK-Sample-AspNetAuth (Worker2 and Auth3):

```jsonc
// Before.
"Local": { "AuthCenterParty": "Sample/Auth3/$Auth3/#Dev", "TrustAnchors": { "Sample/Auth3/$Auth3/#Dev": "#Dev" } },
"Defaults": { "ListeningAddress": [ "tcp:127.0.0.1:37300" ] },
"Parties": [ { "PartyName": "$Front", "AuthCenterRemote": true, "AutoTrustKey": "Once" } ]
// After.
"Local": {
  "AuthCenterRemote": { "Party": "Sample/Auth3/$Auth3/#Dev" },
  "KeyManagement": { "TrustAnchors": { "Sample/Auth3/$Auth3/#Dev": "#Dev" } }
},
"Defaults": { "Transport": { "ListeningAddress": { "tcp": "127.0.0.1:37300" } } },
"Parties": [ { "PartyName": "$Front", "AuthCenterRemote": true, "KeyManagement": { "AutoTrustKey": "Once" } } ]
```

In a test configuration: `c["Parties:0:AutoTrustKey"]` becomes `c["Parties:0:KeyManagement:AutoTrustKey"]`,
`c["Defaults:ListeningAddress:0"] = "tcp:127.0.0.1:37300"` becomes `c["Defaults:Transport:ListeningAddress:tcp"] = "127.0.0.1:37300"`
(`ListeningAddress` is keyed by transport type: U32).

**Behavior:**
- **The keys of a party:** in a `Local`, `PublicUrl`, `Assemblies` and `DefaultAssembly`; on a remote, its identity
  (`FullName`, `DomainName`, `PartyName`, `EnvironmentName`), `Address`, `Assemblies` and `DefaultAssembly`. Any other key
  must be a feature: an unknown key is a warning, an error in `StrictConfigurationMode`.
- A section declares its feature (U4): `"Defaults": { "Transport": { ... } }` declares Transport for the parties below
  (KeyManagement and Transport are allowed by default anyway).
- A setting is looked up as before (the party's own section, then the nearest `"Defaults"`), at its new path. The local
  settings (`RecoveryPublicKey`...) are still read from the `Local` only: one of them in a `"Defaults"` is an error (U32).
- **CngKeyStore** is an option of KeyManagement, enabled by default when CK.AppIdentity.KeyManagement.Cng is referenced
  (as before): `"KeyManagement": { "CngKeyStore": false }` puts the keys of a party in files. Its section is resolved as a
  whole (the party's, otherwise the nearest `"Defaults"`'s), not value by value. An invalid value (an unknown key, a value
  that is not a boolean) fails the setup instead of a warning. `CngCoreKeyStore`'s constructor is
  `( DefaultCoreKeyStore fallback, IServiceProvider? services )`.
- **PasswordLost** is an option of the AuthCenter (CK.UserProfile.UserPassword.Lost now references
  CK.AppIdentity.AuthCenter.Local), opt-in (U48): `"AuthCenter": { "PasswordLost": true }` (or its section) turns the
  lost password flow on; without it, the flow is off (no recovery mail, the anonymous command answers the same; a
  recovery link is refused). An
  application that is not an Authentication Center has no lost password flow. `PasswordLostTokenService.FallbackLifetime`
  is `PasswordLostOption.DefaultTokenLifetime`, and the service has `Option` and `IsEnabled`. It exists only with the
  "Password" option of the AuthCenter and the "MailSender" feature of the party (`[Requires<AuthCenterPasswordOption>]`,
  `[Requires<MailSenderFeatureDriver>]`): declared without them, it is an
  error. "UserInvitation" (CK.UserManagement.UserInvitation, opt-in too) requires "MailSender".

**Check:** the parties start without "unknown key" warnings. CK-Sample-AspNetAuth, CK-Ng-Admin, CK-Ng-User-UserProfile and
the tests of CK-AppIdentity-Transport are migrated this way.

## U8. An option declares its data

An option (`IPartyComponentOption<TOwner>`: an option of a feature driver or of a client feature) declares its name and
whether it is opt-out, reads its configuration in its constructor, and its owner holds it.

**Detect:** `[FeatureOption]` or `[PartyClientOption]`; an override of `HttpEndpointOption.Initialize`, `HostingClientOption.Initialize` or
`ClientFeature.InitializeOptions`; a call to `PartyComponentOptionInfo.Create( services )`; an owner that selects its
options itself (`PartyComponentOptionDirectory.TrySelect` followed by `Create`).

**Do:**

1. **The attribute names the option:** `[FeatureOption]` becomes `[PartyFeatureOption( "Name" )]`
   (CK.AppBuilder.Abstractions, namespace `CK.AppIdentity`), `[PartyClientOption]` becomes
   `[PartyClientFeatureOption( "Name" )]` (same package and namespace). Keep the former name, the type name without its
   "Option" suffix. An option is opt-in; `OptOut = true` is for an option whose "on" is the safe state ("CngKeyStore",
   "StaticFiles"): an option that had `IsEnabledByDefault = true` for another reason becomes opt-in and its
   configurations list it (U48). From CK.UserProfile.UserPassword.Lost:

   ```csharp
   [PartyFeatureOption( "PasswordLost" )]
   public sealed class PasswordLostOption : IPartyComponentOption<LocalAuthCenterFeatureDriver>
   ```

   `PartyComponentOptionInfo.IsEnabledByDefault` is its `OptOut`.
2. **The option's constructor reads its configuration:** a parameter of type `IConfiguration`
   (Microsoft.Extensions.Configuration; a plain one, at most one) is the option's section, null when the option is enabled
   by default or by `true`. It reads it into its properties and **throws on an invalid value**; the other parameters are
   services, as before. From CK.AppIdentity.HttpEndpoint:

   ```csharp
   [PartyFeatureOption( "ForwardedHeaders" )]
   public sealed class ForwardedHeadersOption : HttpEndpointOption
   {
       public ForwardedHeadersOption( IConfiguration? configuration )
       {
           if( configuration == null )
           {
               Throw.CKException( "It must be a section with \"KnownProxies\" or \"KnownNetworks\": the proxies are never trusted by default." );
           }
           // ... reads the keys, Throw.CKException( ... ) on an invalid value ...
           Options = options;
       }

       public ForwardedHeadersOptions Options { get; }
   ```

   The messages don't need the configuration path: the owner logs "Unable to create the option '{path}': {message}".

   Instead of an `IConfiguration`, an option can receive a configuration model (U29): its section is then read and
   validated for it, key by key along the `"Defaults"`.
3. **An owner gets its options:** a feature driver reads the options of a party with `GetOptions( party )` or
   `GetOption<T>( party )` (null when it is disabled): the base class creates them before the driver's setup. A client
   feature reads `Options` or `GetOption<T>()`. `ClientFeature.InitializeOptions` is gone. A service of the package that
   brings an option asks the owner (`keyManagement.GetOption<CngKeyStoreOption>( party )`): it never reads the
   configuration itself.
4. **An owner that checks the keys of its section** accepts its option names:
   `PartyComponentOptionDirectory.IsOptionName( ownerType, key )`.
5. **A test without engine** registers its options with `services.AddPartyComponentOptions( typeof( MyOption ) )`
   (CK.Testing.AppIdentity): they are created by reflection, in the given order (no requirements).

**Behavior:**
- The option of a feature driver is looked up in the feature's section of the party, then in the nearest `"Defaults"`
  (its whole section; an option with a configuration model is read key by key along all of them, U29).
- An option that throws fails the setup of the party (an option of a feature driver) or makes the client an error (an
  option of a client feature).
- The name of an option is unique among the options of its owner.
- **An option can require a configurable type of its level or above** (`[Requires<T>]`, not optional): a party feature
  for an option of a feature driver or of a client feature (`[Requires<MailSenderFeatureDriver>]`). Outside the options of its owner, the requirement doesn't order it but means "only with it", as
  between options: an opt-out option that is not declared is disabled without it (an information is logged), an option
  enabled explicitly is an error, at run time and, for an explicit option of a party, at build time. An option of
  a party component can require a feature driver only (the engine refuses another type).
- The engine refuses more than one `IConfiguration` parameter and a parameter of a derived configuration type
  (`IConfigurationSection`, `ImmutableConfigurationSection`).

**Check:** no `[FeatureOption]`, `[PartyClientOption]`, `Initialize` nor `InitializeOptions` override is left and the engine runs. CK-AspNet (`ForwardedHeadersOption`),
CK-TS-AspNet (`StaticFilesOption`), CK-AppIdentity-Transport (`CngKeyStoreOption`) and CK-Ng-User-UserProfile
(`PasswordLostOption`) are migrated this way.

## U9. The renamed packages: `CK.Testing.Engine.*`, CK.TypeCache, CK.TypeSet

"Engine" in a package name now means that the package generates and compiles C# code. The testing packages that run
the engine are named `CK.Testing.Engine.*`; the cache of the types and the type sets, which generate nothing (a
configuration tool can use them), lose "Engine".

| Was (explo/cris-auth) | Is (explo/uc) | Repository, version line |
|---|---|---|
| CK.Testing.StObjEngine | CK.Testing.Engine | CK-StObj, 37.0.0-0.uc |
| CK.Testing.AspNetServer | CK.Testing.Engine.HttpEndpoint | CK-AspNet, 25.0.0-0.uc |
| CK.Testing.SqlServerEngine | CK.Testing.Engine.SqlServer | CK-Database, 37.0.0-0.uc |
| CK.Testing.SqliteEngine | CK.Testing.Engine.Sqlite | CK-Sqlite, 19.0.0-0.uc |
| CK.Testing.TypeScriptEngine | CK.Testing.Engine.TypeScript | CK-TypeScript, 4.0.0-0.uc |
| CK.Testing.AppIdentity.Cris | CK.Testing.Engine.AppIdentity.Cris | CK-AppIdentity-Transport, 4.0.0-0.uc |
| CK.Testing.AppIdentity.AuthCenter | CK.Testing.Engine.AppIdentity.AuthCenter | CK-AppIdentity-Transport, 4.0.0-0.uc |
| CK.Testing.Cris.Authentication | CK.Testing.Engine.Cris.Authentication | CK-Cris, 3.0.0-0.uc |
| CK.Engine.TypeCollector (CK-StObj) | CK.TypeCache, and CK.TypeSet for `BinPathTypeGroup` | CK-ResourceSpace and CK-Engine, 36.0.2-0.uc |

CK.Testing.AppIdentity and CK.Testing.AppIdentity.TransportLayer keep their names (they don't run the engine).

Two moves keep the package names:
- **CK.AppBuilder and CK.AppDeployment** are produced by CK-AppBuilder (version line 37.0.1-0.uc), no longer by CK-StObj:
  a `<PackageReference>` only takes the new version.
- **The declarations of the configuration** are in **CK.AppBuilder.Abstractions** (CK-Abstractions, 32.0.0-0.uc): the
  configuration attributes of CK.Abstractions (`IConfigurableTypeAttribute`, `[Configuration...]`),
  `IConfigurationModel` (`ICKomposableAppBuilder` is in CK.Engine.Configuration), `[PartyFeature]`, `[PartyFeatureOption]`,
  `IPartyComponent`, `IApplicationIdentityFeatureDriver`, `IPartyComponentOption<TOwner>`, `[PartyClientFeature]`,
  `[PartyClientFeatureOption]` and `[PartyClientFact]` (its `IsValidKey` and `IsValidValue` are the rules of the facts).
  The namespaces don't change. CK.AppIdentity and CK.Engine.Configuration bring it: only a project that uses them
  without these references (a CK.Abstractions only package) references it.

**Detect:** a `<PackageReference>` to a name of the first column; `using CK.Engine.TypeCollector;`;
`using CK.Testing.AppIdentity.Cris;`; a `CKDEPRECATED` build error.

**Do:**
1. Replace the package references (the second column, the version of its repository's line). A test project rarely
   references CK.TypeCache or CK.TypeSet directly: CK.Engine brings them.
2. `using CK.Engine.TypeCollector;` becomes `using CK.TypeCache;` (`GlobalTypeCache`, `ICachedType`, `AssemblyCache`,
   the engine attributes' implementations), plus `using CK.TypeSet;` where `BinPathTypeGroup` is used (the project must
   reference CK.TypeSet, directly or through CK.Engine).
3. `CK.Testing.AppIdentity.Cris` (the namespace of CK.Testing.AppIdentity.Cris: `RunningApplication`,
   `RunningApplicationPair`, the test commands) becomes `CK.Testing.Engine.AppIdentity.Cris`.

The helpers of the other testing packages stay in the `CK.Testing` namespace: their consumers change only the
package reference.

**Behavior:** the last version of CK.Testing.StObjEngine, CK.Testing.AspNetServer, CK.Testing.SqlServerEngine,
CK.Testing.SqliteEngine, CK.Testing.TypeScriptEngine and CK.Testing.AppIdentity.Cris is a tombstone: a project that
depends on it, directly or not, fails with a `CKDEPRECATED` error that names the replacement. The generated
`jest.config.js` of the TypeScript tests changes its comment ("CK.Testing.Engine.TypeScript uses this"): a build impact
to commit.

**Check:** no name of the first column is left in a `.csproj` and no `CK.Engine.TypeCollector` in the code; the
repository builds. Every repository of the World is migrated this way.

## U10. No tenant domain is added from a free configuration at run time

A tenant domain is configured: it is a `Parties` entry of the root that has its own domain (`"FullName":
"Acme/$Acme"`), in the `ckonf.json` of the App (or the configuration of a test). A tenant created at run time is an
instance of an Opened tenant template (U17): nothing creates a tenant from a free configuration anymore (it would have
nothing to be created again from at the next start).

**Detect:** `AddTenantDomainAsync`, `AddPartiesAsync` or `AddedDynamicParties` (CK.AppIdentity.Abstractions).

**Do:**
- A tenant added at run time becomes a configured one:

  ```csharp
  // Was: var acme = await service.AddTenantDomainAsync( monitor, c => { c["FullName"] = "Acme/$Acme"; c["Parties:0:PartyName"] = "AcmeBox"; } );
  c["Parties:0:FullName"] = "Acme/$Acme";
  c["Parties:0:Parties:0:PartyName"] = "AcmeBox";
  // ...
  var acme = service.TenantDomains.Single();
  ```

- `AddPartiesAsync` that added remotes only: `AddMultipleRemotesAsync` on the root (an `ILocalParty`), or
  `AddRemoteAsync` for one remote. A remote can still be added at run time to a configured tenant domain
  (`tenant.AddRemoteAsync`) and destroyed (`IOwnedParty.DestroyAsync`).
- A test whose subject was the lifecycle of a dynamic tenant (destroying it, a static feature refused on it) is removed:
  CK.AppIdentity tests it.

**Behavior:** `ITenantDomainParty` is still an `IOwnedParty`; `IsDynamic` is false for every tenant domain (a
configured one can't be destroyed).

**Check:** none of the three names is left. CK-AppIdentity-Transport (AuthCenter and transport tests) and CK-AspNet
(HttpEndpoint tests) are migrated this way.

## U11. The mail features: "MailSender" and "MailRelay"

How a party sends its mails is the **"MailSender"** feature of CK.Mailer (it was "EmailSender"): each local party (the
root and its tenant domains) has its own **named** senders, grouped by kind (an option of the feature: "MailKit", from
CK.Mailer.MailKit; it was "Smtp"). The party that sends the mails of other parties is the **"MailRelay"** feature (it was
"MailSender"): CK.AppIdentity.MailRelay.Local, CK.AppIdentity.MailRelay.Remote and CK.IO.MailRelay (CK-Mailer, the
`explo/uc` version line of CK.Mailer) replace CK.AppIdentity.MailSender.Local, .Remote and CK.IO.MailSender.

**Detect:** a `"MailSender"` or `"MailSenderRemote"` key (the relay); an `"EmailSender"` key; a reference to
CK.AppIdentity.MailSender.Local, CK.AppIdentity.MailSender.Remote or CK.IO.MailSender; `EmailSenderFeatureDriver`,
`IEmailSenderFactory`, `EmailSenderFactory`, `SmtpEmailSenderFactory`, `RemoteMailSender`, `MailSenderHandler`,
`LocalMailSenderFeatureDriver`, `RemoteMailSenderFeatureDriver`.

**Do, in this order** (the key `"MailSender"` changes its meaning: rename the relay first):
1. **The relay:** `"MailSender": true` (the relay, in its `Local`) becomes `"MailRelay": true`, `"MailSenderRemote"`
   (on a remote) becomes `"MailRelayRemote"`; the package references and the namespaces `CK.AppIdentity.MailSender` and
   `CK.IO.MailSender` become `CK.AppIdentity.MailRelay` and `CK.IO.MailRelay`; the types:
   `LocalMailSenderFeatureDriver` -> `LocalMailRelayFeatureDriver`, `RemoteMailSenderFeatureDriver` ->
   `RemoteMailRelayFeatureDriver`, `MailSenderHandler` -> `MailRelayHandler` (`RemoteMailSender` is gone: a relay is a
   sender of its local party).
2. **The senders:** `"EmailSender"` becomes `"MailSender"`, each sender is named inside its kind, `"Default"` names the
   default one when there are several. From CK-Sample-AspNetAuth (Auth3):

   ```jsonc
   // Was: "EmailSender": { "Smtp": { "SendEmail": false, "UsePickupDirectory": true, "PickupDirectory": "Mails", "From": "noreply@sample.local" } }
   "MailSender": {
     "MailKit": {
       "NoReply": {
         "SendEmail": false,
         "UsePickupDirectory": true,
         "PickupDirectory": "Mails",
         "From": "noreply@sample.local"
       }
     }
   }
   ```

   An array of senders of one kind (`"Smtp": [ {...}, {...} ]`) becomes several named senders. A
   `"RequiredAuthentication"` key (a typo, it was ignored) is removed: the key is `"RequiresAuthentication"`.
3. **A party that sent through its relay:** `"EmailSender": { "MailSender": true }` is removed: each remote that declares
   `"MailRelayRemote"` is a sender of its local party, named after it (`"$Backend"`). `"MailRelayRemote": { "Sender": "Support" }`
   asks the relay for its "Support" sender.
4. **A sender kind** (an `EmailSenderFactory`) becomes an option of the feature: a `MailSenderOption` decorated with
   `[PartyFeatureOption( "Name" )]` that reads its named senders in its constructor
   (`MailSenderOption.ReadNamedSenders`, see U8).
5. **The code that sends mails:** `IDefaultEmailSender` is unchanged (the default sender of the root party). The senders of
   another local party: `party.GetMailSender( name )` (`MailSenderExtensions`, the default one when `name` is null) or its
   `MailSenders` feature.
6. **PasswordLost** (CK.UserProfile.UserPassword.Lost) accepts `"AuthCenter": { "PasswordLost": { "Sender": "..." } }`,
   **UserInvitation** (CK.UserManagement.UserInvitation, which now references CK.AppIdentity.AuthCenter.Local) is the
   "UserInvitation" option of the AuthCenter (always enabled: `"UserInvitation": false` is an error) and accepts
   `"AuthCenter": { "UserInvitation": { "Sender": "..." } }`;
   `PasswordLostMailer` and `UserManagementMailer` (CK.UserManagement.UserInvitation) no longer take an
   `IDefaultEmailSender` in their constructor (a specialization drops it): they send with the senders of their local party.

**Behavior:**
- A mail goes through **one** sender (several senders used to send each mail several times).
- The senders of a tenant domain are its own (they all went to the root).
- With several senders and no `"Default"`, an unknown `"Default"`, an unknown key of a MailKit sender or an invalid
  value: the start of the application fails. A remote that declares `"MailSender"` is a start error.
- A missing sender (an unknown name, a relay not connected yet, a party without "MailSender") fails the sending of the
  mail (the `SendResponse.ErrorMessages` say why), it doesn't throw.
- A relay sends with the sender that the caller names, else its `"MailRelay": { "Sender" }`, else its default; it never
  relays to another relay.

**Check:** no `"EmailSender"`, `"MailSenderRemote"` nor `"Smtp"` key is left, no `"MailSender": true` (it is
`"MailRelay"`), and the application starts. CK-Ng-User-UserProfile, CK-Ng-Admin and CK-Sample-AspNetAuth (their
samples, the PasswordLost tests) are migrated this way.

## U12. The Fluid aspect is gone

CK.Template.Fluid is a library: its templates need no engine aspect. The build-time check of the templates (a
`Res/Templates/*.liquid` resource that doesn't parse fails the build) is done by the engine of each template package
(`FluidTemplatePackageAttributeImpl`, CK.Template.Fluid.Engine), for every application that uses it.

**Detect:** `FluidAspectConfiguration` (`<Aspect Type="CK.Setup.FluidAspectConfiguration, CK.Template.Fluid" />` in a
`CKSetup.xml`, `EnsureAspect<FluidAspectConfiguration>()` in a test).

**Do:** remove it.

**Behavior:** the templates of every template package are checked, with or without configuration (they were checked
only when the aspect was configured).

**Check:** no `FluidAspectConfiguration` is left. CK-Ng-Admin (its sample) is migrated this way.

## U13. "PFeature" is renamed "Model"

An assembly whose types the engine registers and engineers (the deployed code, as opposed to an Engine) is a **Model**
(CK.Abstractions, `CK.Setup` namespace).

**Detect:** `IsPFeature`, `IsPFeatureDefiner`, `RemovePFeature` (an `AssemblyInfo.cs`), `AssemblyKind.PFeature`.

**Do:** `[assembly: IsPFeature]` becomes `[assembly: IsModel]`, `[IsPFeatureDefiner]` becomes `[IsModelDefiner]`,
`[RemovePFeature( "X" )]` becomes `[RemoveModel( "X" )]`; in code that reads the assemblies (CK.TypeCache):
`AssemblyKind.PFeature`/`PFeatureDefiner` become `Model`/`ModelDefiner`, `CachedAssembly.PFeatures`/`AllPFeatures`
become `Models`/`AllModels`.

**Behavior:** the legacy attributes recognized by their name (`IsModelAttribute`, `IsModelDependentAttribute`,
`IsSetupDependencyAttribute`, `ExcludeFromSetupAttribute` of the former CK.Setup packages) are no longer recognized: an
assembly that still uses them is classified by its references only.

**Check:** no `PFeature` is left. CK-Cris-TypeScript (CK.Cris.AspNet) and CK-Sqlite (CK.Sqlite.Model) are migrated this way.

## U14. The database is the "SqlServer" real object of `ckonf.json`

The database is a configurable type of a model, found in the type sets of the Apps: the "SqlServer" configurable real
object (`SqlServerConfiguration`, CK.SqlServer.Setup.Model, CK-Database: U44), configured in the `"RealObjects"` at the
root of the builder's `ckonf.json` (of its AppContext in a central configuration). The 3 steps setup (Setupable) is an
implementation detail of it: it has no configuration of its own.

**Detect:** a `CKSetup.xml` with `SetupableAspectConfiguration` or `SqlSetupAspectConfiguration`; a builder's `Program.cs`
that calls `EnsureAspect<SetupableAspectConfiguration>()` or `EnsureAspect<SqlSetupAspectConfiguration>()`; a
configuration key `AppIdentity:Local:SqlServer:DefaultDatabaseConnectionString`.

**Do:**
1. Move the database configuration to the root of the builder's `ckonf.json` (from CK-Ng-Admin's sample):

   ```jsonc
   "RealObjects": {
     "SqlServer": { "DefaultDatabaseConnectionString": "Server=.;Database=AdminSampleDB_LOCAL;Integrated Security=True;TrustServerCertificate=true" }
   },
   ```

   The keys: `DefaultDatabaseConnectionString`, `Databases` (by logical name: `"histoDB": { "ConnectionString": "...",
   "AutoCreate": true }`), `GlobalResolution`, `IgnoreMissingDependencyIsError`. Remove the `<Aspect>` elements from the
   `CKSetup.xml` (and the file when nothing is left in it), and the `EnsureAspect` code from the `Program.cs` (it becomes
   `return await CKomposableAppBuilder.RunAsync();`).
2. The run time connection string is `"RealObjects:SqlServer:DefaultDatabaseConnectionString"` of the host's
   `appsettings.json` (the section is written at the same path, U44); the default database (`SqlDefaultDatabase`) takes
   it from `SqlServerConfiguration`, whose start values are read from it. `AppIdentity:Local:SqlServer:...` never
   applied (the section is `CK-AppIdentity`).
3. A model package that configures what the Apps of an AppContext share declares a configurable real object (U44); its
   engine side is an engine attribute on it (U46). What an App configures is its singletons (U40).

**Behavior:**
- "SqlServer" applies as soon as an App references CK.SqlServer.Setup.Model (a real object has no activation:
  `"SqlServer": false` is an error); without `DefaultDatabaseConnectionString`, the build fails. Tests that build their `EngineConfiguration`
  (`EnsureSqlServerConfigurationAspect`) are unchanged.
- An unknown key of the "SqlServer" section, an invalid value: the build fails.
- The engines that the models require (their `[RequiredEngine]`) must be referenced by the builder (or the test
  project): the missing ones are listed in one error before the run (they were a `TypeLoadException` deep in it).

**Check:** no `SetupableAspectConfiguration` nor `SqlSetupAspectConfiguration` in a builder; the hosts' `appsettings.json`
have a `"RealObjects": { "SqlServer" }` section (unless its values are burnt: U18). CK-Ng-Admin, CK-Ng-User-UserProfile, CK-Ng-Zorro-Contrib, CK-Sample-AspNetAuth (Auth3)
and CK-Sample-MultiBinPath (two Apps, one database) are migrated this way.

## U15. Globalization is configured in `ckonf.json`

The back-end translations of an App are the "Globalization" singleton (`GlobalizationConfiguration`,
CK.Globalization.Abstractions, CK-Globalization-Engine: see U40): `GlobalizationAspectConfiguration`,
`GlobalizationBinPathAspectConfiguration` and their extension `GetActiveCultures()` are gone.

**Detect:** a `CKSetup.xml` with `CK.Setup.GlobalizationAspectConfiguration, CK.Globalization.Engine` or a
`<Globalization ActiveCultures="..." />` BinPath element; a call to `GlobalizationBinPathAspectConfiguration.GetActiveCultures()`.

**Do:**
- Configure the singleton in the `"Singletons"` of the App of the builder's `ckonf.json` (from CK-Ng-Admin's sample):
  `"Singletons": { "Globalization": { "ActiveCultures": "fr" } }` (or an array of culture names), and remove it from the
  `CKSetup.xml`.
- A call to `GetActiveCultures()` is removed: the engine parses the configured cultures.

**Behavior:** see U40: the singleton applies in every App whose type set holds it, its cultures sniffed from the locale
files of the packages without configured `ActiveCultures`; an unknown key of its section fails the build.

**Check:** no `CK.Globalization.Engine` in a `CKSetup.xml`. CK-Ng-Admin and CK-Ng-User-UserProfile (their samples)
configure it this way.

## U16. The central configuration of a solution

A solution of several AppContexts (several parties) can describe them once: a `ckonf.json` at the root of the
repository (its git root, next to `#Dev`). Each Builder then generates its own `ckonf.json` from its AppContext before
reading it: the
domain, the defaults shared by the Apps and the links between the parties are written once. It is optional: a
repository without it is unchanged.

**Detect:** a repository with several "XXX.Builder" projects whose `ckonf.json` repeat the same domain, the same host
sections (`Logging`, `CK-Monitoring`), or describe the two sides of a connection in their `Parties`.

**Do:**
1. **Create the `ckonf.json` at the root of the repository** (from CK-Sample-AspNetAuth, shortened):

   ```jsonc
   {
     "Domain": "Sample/Auth3",
     "GlobalDomainPrefix": "Sample",
     "Defaults": {
       "App": {
         "Logging": { "LogLevel": { "Default": "Warning" } },
         "CK-Monitoring": { "GlobalDefaultFilter": "Debug", "GrandOutput": { "Handlers": { "Console": true, "TextFile": { "Path": "Text" } } } }
       }
     },
     "AppContexts": {
       "Auth3": {
         "RootPath": "Auth3",
         "RealObjects": { "SqlServer": { "DefaultDatabaseConnectionString": "Server=.;Database=CKSampleAuth3;Integrated Security=True;TrustServerCertificate=true" } },
         "App": {
           "Defaults": { "Transport": { "ListeningAddress": { "tcp": "127.0.0.1:37300" } } },
           "Local": { "AuthCenter": { ... } }
         }
       },
       "Front": { "RootPath": "Front", "App": { "Local": { "HttpEndpoint": { "Urls": "http://localhost:5300" } } } },
       "Worker": { "RootPath": "Worker", "App": {} }
     },
     "Links": [
       { "From": "$Front", "To": "$Auth3", "Link": { "AuthCenterRemote": true, "Address": "tcp:127.0.0.1:37300", "KeyManagement": { "AutoTrustKey": "Once" } } },
       { "From": "$Worker", "To": "$Auth3", "Link": { "Address": "tcp:127.0.0.1:37300", "KeyManagement": { "AutoTrustKey": "Once" } } },
       { "From": "$Auth3", "To": "$Front", "Link": { "AuthCenterRemote": true, "KeyManagement": { "AutoTrustKey": "Once" } } },
       { "From": "$Auth3", "To": "$Worker", "Link": { "KeyManagement": { "AutoTrustKey": "Never" } } }
     ]
   }
   ```

   - **`"AppContexts"`** are keyed by their name (U30); `"RootPath"` (optional, relative to the root, downward only) is
     the folder of the Builder (`{RootPath}/{Name}.Builder`) and of the projects of the Apps. The entry of an
     AppContext is the content of its Builder's `ckonf.json` (U1: `"RealObjects"`, `"App"` or `"Apps"`) without what the
     other keys give.
   - **`"Domain"`** (and `"Environment"`, `#Dev` by default) gives the `FullName` of each App that doesn't write it:
     `{Domain}/{Party}/{Environment}` (the name of an App is its party: U24). `"Domain"` and `"GlobalDomainPrefix"` also
     name the projects of the Apps (U24).
   - **`"Defaults": { "App": { ... } }`** is merged in each App: an App's own value wins, the objects are merged.
   - **`"Links"`:** a link is the remote entry that `From` has for `To`: `"Link"` is the content of the entry (without
     its `PartyName`, which is `To`), appended to the `Parties` of `From` in the order of the links. Each side of a
     connection is a link of its own; a link without its reverse is valid. A remote outside the solution stays in the
     `Parties` of its App; a remote both linked and in the `Parties` is an error.
2. **Move the comments into it.** The Builders' `ckonf.json` are generated: run the Builders (a `ckli build` commits
   them as build impacts) and commit them.

**Behavior:**
- **A Builder's `ckonf.json` is generated** when the repository has a central configuration: its first line is
  `// Generated from ../../ckonf.json: do not edit.`, it is written when it changes, without the comments. Edit the
  central file, never the projection.
- **Every Builder of the repository manages an AppContext of `"AppContexts"`:** otherwise its build fails ("The
  Builder ... manages no AppContext of the central configuration").
- **The names of the Apps are unique in the solution;** a root key that no package handles is an error (`Environment`
  and `Links` are handled by CK.AppIdentity.Engine, `Domain` and `GlobalDomainPrefix` are the central configuration's).
  The keys of a link are checked by the Builder of `From`, like the `Parties` it validates.

**Check:** the Builders' `ckonf.json` start with the "Generated from" line; the hosts' `appsettings.json` are unchanged
by the move. CK-Sample-AspNetAuth (five AppContexts, eight links) is migrated this way.

## U17. The fleets and the templates of parties

A party described once can have several instances: a **template** is a section with `"InstanceCount": n` or
`"Instances": [ "Top", "Red" ]` (`ConfigurationTemplate`, CK.Configuration). Its values use the placeholders of an
instance: `{Index}` (1-based), `{Name}` (the item of `"Instances"`, or the index), `{n+Index}` (`"{5400+Index}"`), and,
in a template inside a fleet, the fleet's qualified by its App name (`{Trolley.Name}`): the innermost template wins. The
placeholders are in the values, never in the keys; a `{...}` that is none of these forms is left as is. It is new: nothing
to migrate, but a project that wants several identical parties uses it.

**Detect:** several builders, or several entries of `"Parties"`, that differ only by a name, a port or a path.

**Do:**
1. **A fleet is an App with instances** (from CK-Sample-AspNetAuth, its central `ckonf.json`):

   ```jsonc
   "Worker/Worker.Builder": {
     "App": {
       "InstanceCount": 2,
       "CK-Monitoring": { "GrandOutput": { "Handlers": { "TextFile": { "Path": "Text/{Name}" } } } }
     }
   }
   ```

   Its party name must use `{Name}` or `{Index}` (a build error otherwise): with a central configuration, its derived
   `FullName` is `{Domain}/${App}-{Name}/{Environment}` (`$Worker-1`, `$Worker-2`); without it, write it
   (`"FullName": "Sample/$Worker-{Name}/#Dev"`). Template what the instances must not share (ports, paths).
2. **The links of the central configuration name a fleet by its pattern:** `{ "From": "$Worker-{Name}", "To": "$Auth3" }`
   is a remote of every instance; `{ "From": "$Auth3", "To": "$Worker-{Name}" }` is a remote template on Auth3 (the
   fleet's `"InstanceCount"` copied in the entry): one remote per instance, its values can use the placeholders
   (`"Address": "tcp:10.0.0.1:{37300+Index}"`).
3. **A template entry of `"Parties"`** (with or without a central configuration) is a tenant domain or a remote per
   instance: `{ "FullName": "Shop-{Name}/$Shop-{Name}", "Instances": [ "Paris", "Lyon" ] }`.
4. **Start an instance:** the host of a fleet needs `--Instance=<Name or index>` (the `"Instance"` configuration key);
   `#Dev/Start.ps1` starts every configured instance. A test that builds the host with `CKomposableAppHost.Build` passes it
   in its arguments (`CKomposableAppHost.Build( ["--Instance=2"], ... )`).
5. **An Opened fleet accepts dynamic instances** (from CK-Sample-AspNetAuth, its central `ckonf.json`):

   ```jsonc
   "Worker/Worker.Builder": {
     "App": {
       "InstanceCount": 2,
       "MaxInstanceCount": 4,
       "CK-Monitoring": { "GrandOutput": { "Handlers": { "TextFile": { "Path": "Text/{Name}" } } } }
     }
   }
   ```

   `"MaxInstanceCount"` bounds the instances, the configured ones included (`"InstanceCount": 0` is then valid). The
   dynamic instances come after the configured ones and are named by their index (`$Worker-3`, `$Worker-4`): a
   configured name in `"Instances"` can't start with a digit. A dynamic instance is started by hand
   (`dotnet run -- --Instance=3`). The link to the fleet copies `"MaxInstanceCount"` in the remote template of the
   other side; without a central configuration, write it in the entry of `"Parties"`.
6. **An Opened tenant template holds run-time tenant domains** (from CK-Sample-AspNetAuth, Worker2 in its central
   `ckonf.json`):

   ```jsonc
   "Parties": [
     { "DomainName": "Sample/Auth3/Customers/{Name}", "PartyName": "${Name}", "InstanceCount": 0, "MaxInstanceCount": 5 }
   ]
   ```

   A template whose party name is the last part of its domain, with their placeholders, and without `"Address"`, is a
   tenant template; an Opened one is written with a `"DomainName"` that ends with `/{Name}` and the `"PartyName"`
   `"${Name}"` (no `"FullName"`): its run-time tenants are named by their creator (`Acme` is
   `Sample/Auth3/Customers/Acme/$Acme`). In its inner templates, its placeholders are `{Tenant.Name}` and
   `{Tenant.Index}`; a party name inside it can't use `{Tenant.Index}`, and a tenant template can't contain another one.
   The application creates, moves and removes them (`IApplicationIdentityService.AddTenantInstanceAsync( monitor,
   template, "Acme" )`, `SetTenantIndexAsync`, `RemoveTenantInstanceAsync`; `TenantTemplates`, `UnloadedTenants`), or an
   operator does it on the tenants page (CK.Ng.AppIdentity.Tenants of CK-Ng-Admin on the page's App, CK.AppIdentity.Tenants
   of CK-AppIdentity-Transport on the page's App and on the App of the template; both Apps are linked to the
   AuthCenter: the page's App needs no link with the App of the template).
7. **A feature driver that keeps secrets in the private store of a party** deletes them when a run-time tenant is
   removed: it overrides `ApplicationIdentityFeatureDriver.ForgetLocalPartyAsync( monitor, fullName, localStore )`
   (CK.AppIdentity). **A custom `ICoreKeyStore`** (CK.AppIdentity.KeyManagement) implements `DeleteAllKeys( monitor,
   ownerFullName, localStore )`: it destroys every key of the party, never into a trash bin (a store that takes the
   `DefaultCoreKeyStore` delegates to it for the keys it doesn't hold, as `CngCoreKeyStore` does).

**Behavior:**
- One build per fleet: the host's `appsettings.json` keeps the template (`"InstanceCount"` at its root, the
  placeholders); CK.AppHost resolves it at start for its instance. A missing or unknown instance in a fleet, an
  `"Instance"` in a host that is not a fleet: the start fails.
- The builder validates the party of every instance. The instances share their type sets, named by the unresolved
  party name (`$Worker-{Name}`): `PartyComponentDirectory` finds the set of an instance through it.
- A fleet without `"MaxInstanceCount"` is Closed: only the configured instances exist.
- **The holder of an Opened remote template** (Auth3 for the Worker) accepts an unknown caller that is one of its
  dynamic instances as a candidate: a dynamic remote, trusted by an approval only (the enlistment: the approval page
  says "A new instance of $Worker-{Name}"). An `"AutoTrustKey"` other than `"Never"` on an Opened template is refused
  (a `SecurityCritical` error, `"Never"` applies). The holder listens from its start (its candidates call before any
  of their remotes exists). A candidate that doesn't call anymore is destroyed.
- **Nothing else is stored:** an approved instance exists because its identity is pinned in its folder of the store;
  it is created again at the next start. Lowering `"MaxInstanceCount"` below an approved index trashes its pins (a
  warning). The approval page lists the approved instances (`IGetPartyInstancesQCommand`) and removes one
  (`IRemovePartyInstanceCommand`): its pins are trashed, never its folder (in a shared store, it is also the instance's
  own folder, with its private keys), and it can be approved again.
- **A run-time tenant is kept by its record:** `-Local/Instance.json` (`{ "Index": 3 }`) in its folder of the store; it
  is created again at start, before the approved remote instances. Its index is the first free one at its creation (no
  configured instance, no loaded tenant has it, up to `"MaxInstanceCount"`). A record that the configuration contradicts
  (its index taken by a configured instance, or above a lowered bound) is not loaded but kept (`UnloadedTenants`, with
  its reason): `SetTenantIndexAsync` moves it to a free index. Its removal destroys its keys and trashes the rest of its
  private store: a new tenant of the same name is a new identity.
- **The central configuration checks the tenant templates:** an Opened one owns its domain prefix (no other tenant
  template with it, no party of the System directly under it), and in a fleet App a tenant template uses the
  placeholder of its App (`{Worker.Name}`): each process of a fleet has its own tenants.
- **A local party runs in one process at a time:** it holds a lock on its private store (`-Local/$Lock.Party`) while it
  runs. Two hosts started with the same `--Instance`, or the same App started twice on the same store, fail to start
  ("already running in another process"); a test that starts a party must dispose it before starting it again. The
  lock is released when the start fails. The test projects of a solution run in parallel processes: the test server of
  CK.Testing.Engine.HttpEndpoint (`CreateRunningAspNetServerAsync`) uses the `TestStore` folder of its test project
  (unless its identity configures a `"StoreRootPath"`), not the store of the user that all the test projects shared.
- **An enlistment can't be pushed out:** a holder keeps 4 pending keys per remote, a revealed one is never evicted, and
  when all are revealed a new key is refused until one expires. The pending approval says how many keys compete for a
  party (`IPendingApproval.CompetingKeyCount`): the approval page warns when there are several.
- **The AuthCenter is the hub of the System's administration:** a party command whose target is not a remote of the
  current local party goes through its remote AuthCenter (`IPartyRelay` of CK.AppIdentity.Cris, implemented by
  CK.AppIdentity.AuthCenter), as an `IPartyRoutedCommand` along [the party, the AuthCenter, the target]: it was "no
  route" before. The AuthCenter is also the directory: `IGetAcceptingRemotesQCommand` lists its remotes that accept a
  command (the tenants page finds the Apps that hold tenant templates this way).

**Check:** the builder's log has "Checking the 2 instances of the party" ("Checking the 3 instances" for an Opened
fleet: its first dynamic instance is checked too); `#Dev/Start.ps1` lists `Worker.Host[1]` and `Worker.Host[2]`.
CK-Sample-AspNetAuth (the Worker, an Opened fleet of two, at most four; Worker2, an Opened tenant template of five) is
migrated this way.

## U18. The configuration levels and `"$LOCK"`

A configuration value has a level (`ConfigurationLevel`, CK.AppBuilder.Abstractions, CK-Abstractions): `Compile`
(fixed by the build), `Init` (read when the application starts) or `Run` (changed while it runs). The level is a
capability of the code that reads the value: the engine inputs (the compile keys of the contributors) are `Compile`, the
sections that the code reads at start are `Init`. A property declares it with `[Compile]`, `[Init]` (the default, written
for clarity only) or `[Run]` (their base class is `ConfigurationLevelAttribute`): on a property of a configuration model
(U29), when its value can be set; on a property of the section of an App singleton, the capability of its code (U19). A
`[Compile]` value of a model is read by the build and burnt (from NgApp's model, CK.TS.Angular):

```csharp
public sealed class NgAppConfiguration : IConfigurationModel
{
    [Compile]
    public string? RequestPath { get; init; }

    [Compile]
    public int? DevServerPort { get; init; }
```

The configuration can only lower a level, with a `"$LOCK"`. It is new: nothing to migrate, but a project that wants a
value fixed by its build uses it.

**Detect:** an Opened remote template (`"MaxInstanceCount"` on an entry of `"Parties"`, or a link to an Opened fleet)
whose `"KeyManagement": { "AutoTrustKey" }` is not `"Never"`; an `IAppBuilderContributor` of your own that reads a
section of the hosts' configuration at start, or projects a value (`AppConfiguration.ProjectValue`).

**Do:**
1. To fix a value at build time, write a `"$LOCK"` in the object that holds it (in a builder's `ckonf.json`, or in the
   central one: a builder's entry, or `Defaults:App` for every App). From CK-Sample-AspNetAuth (the central
   `ckonf.json`, Auth3's database):

   ```jsonc
   "RealObjects": {
     "SqlServer": {
       "DefaultDatabaseConnectionString": "Server=.;Database=CKSampleAuth3;Integrated Security=True;TrustServerCertificate=true",
       "$LOCK": { "DefaultDatabaseConnectionString": "Compile" }
     }
   },
   ```

   The patterns are relative to the object that holds the `"$LOCK"`: the configuration's `:` paths, where a whole segment
   `*` is any member of an object and `[*]` any item of an array (`"Parties:[*]:Address": "Compile"`,
   `"HttpEndpoint:Kestrel:Endpoints:*:Certificate": "Compile"`). An index (`Parties:0`) is refused. A `"$LOCK"` in a party
   (`"Local"`, an entry of `"Parties"`) locks its value; in a `"Defaults"`, it locks the value of every party below it
   (its own key, otherwise the nearest `"Defaults"`), at the path of each party.
2. An Opened remote template keeps `"AutoTrustKey": "Never"` (or nothing): its dynamic instances are trusted by an
   approval only.
3. A contributor of your own declares what it reads at start, so that a `"$LOCK"` can restrict it:
   `AppConfiguration.DeclareInitSection( path )`; its sections of a kind (the parties of the AppIdentity contributor):
   `AppConfiguration.DeclareAnchor( path, kinds, fallbacks )`. The section of a configurable real object is written at
   its path in the hosts (U44): a `"$LOCK"` in it burns its values in each App that receives it. A package restricts the values of a kind of party with
   `[ConfigurationLock( "OpenedRemoteTemplate:AutoTrustKey", ConfigurationLevel.Compile, Value = "Never" )]` on its feature
   driver: the kind of the parties ("Party", "Local", "TenantDomain", "TenantTemplate", "Remote", "RemoteTemplate",
   "OpenedRemoteTemplate", or "Client" for a client feature), then the path in the type's section. On an option, the
   path is in the option's section, in each concrete owner of the App (`<Owner>:<Option>`: an option of a base owner
   applies to the derived ones). A contributor that knows where the sections of its types are resolves them
   (`IAppBuilderContributor.ResolveSections`); the default is the configurable name.

**Behavior:**
- A `"$LOCK"` is a build input: the builder removes it before anything reads the configuration, it is never projected.
- A value restricted to `Compile` is burnt: it is not written in the host's `appsettings.json` (except a value that is an
  item of an array: its removal would shift the next ones), it is in the generated code (the `CompiledConfiguration` of
  the generated map: `IStObjMap` is an `ICKomposableMap`, CK.AppBuilder.Abstractions), and CK.AppHost adds it after the
  other configuration sources, before the resolution of a fleet's placeholders. A configured value that differs, or a value that a lock covers without being burnt, is ignored with a
  warning (the values are never logged). A literal pattern that matches no value burns its absence.
- **The `[Compile]` values of a model are burnt without a `"$LOCK"`** (the models of the party features of the root
  party and of the client features: `AppConfiguration.AddCompileValue`): the build reads them (the Compile view of the
  model: `ConfigurationModelReader.TryReadCompileView<T>`, its other values at their defaults, not validated), they are
  not in the host's `appsettings.json`, and the model gets them at run time from the generated code, as the other burnt
  values. A `[Compile]` secret is resolved by the build and its value is burnt in the binary (U20). At run time a `[Compile]` value is a key of the model like the others: a test without builder
  configures it (`c["Local:PartyClient:App:NgApp:RequestPath"] = "/"`).
- The build fails on an invalid level or pattern, a locked value that no code declares (`"Logging"`, `"CK-Monitoring"`:
  their `[assembly: ConfigurationAnchor]`, U34, declares them for the tools, not for a `"$LOCK"`), a level above the
  capability of the code (`"Run"` on a value read at start). In the central
  `Defaults:App`, the lowest level of a pattern wins.
- KeyManagement's `AutoTrustKey` other than `Never` written on an Opened remote template fails the build (it was refused
  at run time only, which it still is); a value from a `"Defaults"` is replaced by `Never` (an info).
- A changed `"$LOCK"` changes the signature of the generated code: the engine runs again.

**Check:** the build succeeds; a locked value is not in the host's `appsettings.json` and is in its generated code
(the `_compiledConfiguration` of `CK.StObj.GeneratedRootContext` in `$StObjGen/G0.cs`). CK-Sample-AspNetAuth locks
Auth3's connection string this way.

## U19. The run properties and the dynamic configuration

A value that its code can change while the application runs is a **run property**: a `[Run]`
property of an App singleton (an `ISingletonAutoService` or a real object) that declares its section of the App's
configuration with `[ConfigurationSection( "Name" )]` (CK.AppBuilder.Abstractions, CK-Abstractions). The packages of
the dynamic configuration (CK-Cris-Abstractions, CK-Cris, CK-AppIdentity-Transport) initialize them and change them while
the application runs. It is new: nothing to migrate, but an application that wants to change a value without a restart
uses it.

**Detect:** a singleton property that the application changes while it runs from its own code or a command of its own
(a count of workers, a timeout); a section of the hosts' configuration read by such a singleton.

**Do:**
1. Declare the section and the run properties (from CK.Cris.Executor, CK-Cris):

   ```csharp
   [ConfigurationSection( "CrisExecutionHost" )]
   public sealed partial class CrisExecutionHost : ICrisExecutionHost, ISingletonAutoService
   {
       [Run]
       public int ParallelRunnerCount { get => _runnerCount; set { Throw.CheckOutOfRangeArgument( value >= 1 && value <= 1000 ); Push( value ); } }
   }
   ```

   The declaration is a contract: the setter is thread safe and validates (it throws on an invalid value). The value is
   a basic one (a number, a boolean, a string, an enum, a `TimeSpan`, a `Guid`); a decorated property whose type is a
   class gives access to its own decorated properties (`"Singletons:Section:Options:Delay"`). The owner doesn't read the
   configuration. Only `[Run]` is declared on a property of a section: `[Compile]` or `[Init]` there is a build error
   (what the code reads at start is `Init` anyway), unless the singleton is its own configuration model (U40).
2. In the App: reference **CK.Cris.DynamicConfiguration** (CK-Cris) and, in a CK-AppIdentity application,
   **CK.AppIdentity.DynamicConfiguration** (CK-AppIdentity-Transport: the changes are kept in the store of the root party);
   in its builder, **CK.Cris.DynamicConfiguration.Engine** (CK-Cris). The application that sends the commands references
   **CK.IO.DynamicConfiguration** (CK-Cris-Abstractions); a client application that sends them registers them
   (`[RegisterTypeScriptType( typeof( IConfigurePropertyCommand ) )]`, `IGetRunPropertiesQCommand`), as CK-Sample-AspNetAuth's
   Admin does.
3. Configure the initial value in the App's `ckonf.json`, in its `"Singletons"` (U40, from CK-Sample-AspNetAuth, Auth3):

   ```jsonc
   "Singletons": { "CrisExecutionHost": { "ParallelRunnerCount": 2 } },
   ```

   It is written as is in the host's `appsettings.json` (U43): the path of the run property is
   `"Singletons:CrisExecutionHost:ParallelRunnerCount"`, in `ckonf.json` and at run time. A `"$LOCK"` restricts it (U18,
   at the same path): to `Init`, it is initialized and not changed; to `Compile`, it is burnt.

**Behavior:**
- At start (the `DynamicConfigurationService` is an `IHostedService`), the initial value of each run property is resolved,
  then set once: a configured value that changed since a change was recorded wins (the latest decision), otherwise the
  recorded change, otherwise the configured value; without any of them, the property keeps the value of its code.
- `IConfigurePropertyCommand` (a party command at the Critical level, sent to a local party of the application, directly
  or through the hub of the System): `PropertyPath` ("Singletons:CrisExecutionHost:ParallelRunnerCount"), `Value` and `CurrentValue`
  as texts (invariant culture). The current value is compared (the optimistic concurrency): a conflict fails and its
  message gives the actual value; an invalid value fails with the setter's message; a change made while impersonating
  is refused. A success is recorded ("DynamicConfiguration.json" in the `-Local` store of the root party).
- `IGetRunPropertiesQCommand` lists the run properties that can be changed (the restricted ones are not listed), with
  their type and their current value as a text.
- The accessors are generated (`RunPropertyDirectory`): no reflection at run time. A type that declares a section with
  run properties and is not an App singleton, a run property of another type, are build errors.

**Check:** the build succeeds; `IGetRunPropertiesQCommand` lists the run properties; a change survives a restart.
CK-Sample-AspNetAuth changes Auth3's `ParallelRunnerCount` from the Admin this way.

## U20. The secrets

A secret (a client secret, a password, a connection string with credentials) is never written in a configuration file:
its place holds a **handle**, the name of the secret, that the host resolves when it starts (`ConfigurationSecret`,
CK.AppBuilder.Abstractions). It is new: a plain value still works, but it is in the files.

**Detect:** a secret value in a `ckonf.json` or an `appsettings.json` (`ClientSecret`, `Password`, a connection string
with `Password=`); secrets in the user-secrets of a host (`UserSecretsId` in its `.csproj`).

**Do:**
1. Replace the value by a handle in the `ckonf.json` (from CK-Sample-AspNetAuth's README, a scheme of the AuthCenter):

   ```jsonc
   "Google": {
     "Authority": "https://accounts.google.com",
     "ClientId": "...",
     "ClientSecret": { "$SECRET": "Google:ClientSecret" },
     "Scopes": "openid email"
   }
   ```

   `"$SECRET"` is the only key of its object; a name is made of segments separated by `:` made of letters, digits, `_`
   and `-`. The connection strings of the "SqlServer" real object (U14) accept a handle too
   (`"DefaultDatabaseConnectionString": { "$SECRET": "Db" }`, and the `ConnectionString` of its `"Databases"`).
2. Give the values, by name, as the configuration keys `Secrets:<Name>` of the host:
   - in development, in the `#Dev/Secrets.json` file at the root of the solution (`#Dev` is ignored by git), whose root is
     the content of the `Secrets` section, shared by the parties of the solution:

     ```json
     { "Google": { "ClientSecret": "..." } }
     ```

   - elsewhere, from any configuration source of the host: an environment variable (`Secrets__Google__ClientSecret`), a
     vault provider added by the `configure` action of `CKomposableAppHost.Build`.
3. A package that knows that a value is a secret declares it, so that a plain value is reported at build time:
   `[ConfigurationSecret( path )]` on a configurable type (built like a `[ConfigurationLock]` path: a kind of party, then
   the path in the section of the type, with the `*` and `[*]` patterns), or `AppConfiguration.AddSecretKey( path )`
   from a contributor that reads its keys by hand. In the stack: the client secrets of the "Oidc" scheme family
   (`[ConfigurationSecret( "Party:*:ClientSecret" )]` on `AuthCenterOidcOption`, U21) and the connection strings of the
   "SqlServer" real object (`[ConfigurationSecret]` on the properties of its model).
4. An engine that needs the value at build time (the setup of a development database) reads the whole model of its
   configurable real object with `GenContext.TryReadBuildConfiguration` (U46): the reading resolves its secrets.

**Behavior:**
- The handle is projected as is in the host's `appsettings.json`.
- **A secret of the Compile level** (a `"$LOCK"` to `Compile` on the value, a `[Compile]` secret of a model: U18) is
  resolved by the build and **its value is burnt in the binary**: whoever has the binary has the secret, changing it
  needs a build (a warning says so). Its handle is neither projected nor listed in the manifest of a deployment. The
  development build reads it from `#Dev/Secrets.json`; the build of a deployment from the folder named by the
  `CK_SECRETS_DIRECTORY` environment variable (a file per secret, `__` separating the segments of its name, as the host
  reads it: `ConfigurationSecret.TryReadDirectory`). A missing secret fails the build (a missing optional one leaves its
  path absent), so does a name with the placeholders of a fleet. A deployment that must not burn a secret removes the
  `"$LOCK"` in its overlay (`"$LOCK": null`): from CK-Sample-AspNetAuth's `Deployment/#Production/ckonf.json`:

  ```jsonc
  "RealObjects": { "SqlServer": { "DefaultDatabaseConnectionString": { "$SECRET": "Auth3:Database" }, "$LOCK": null } },
  ```
- The host (CK.AppHost) resolves every handle after the burnt values and the instance of a fleet, through a last
  configuration source: the code reads the value at the path of the handle. A missing secret fails the start, with all
  the missing names at once; a value is never logged.
- An optional handle, `{ "$SECRET?": "<Name>" }`, names a secret that may be missing: its path is then absent (as if
  nothing were configured there), the missing optional names are logged. The deployment chooses it (a one-time
  enlistment ticket, U26; a feature activated by its secret); `ConfigurationSecret.IsHandlePath( path, out valuePath,
  out isOptional )` and `IsHandleKey` recognize both keys.
- At build time, an invalid handle is an error; a plain value where a secret is declared is an information line (the
  development configuration accepts it).
- The legacy SQL setup still writes the connection strings it uses in the generated code and its logs.

**Check:** the build succeeds; the hosts' `appsettings.json` hold the handles; the host starts with the values in
`#Dev/Secrets.json` and fails with the list of the missing names without them.

## U21. The scheme families are options of the AuthCenter

A scheme family of the AuthCenter (OpenID Connect, passkeys, the password and the weak logins) is an option of the
`LocalAuthCenterFeatureDriver` (CK.AppIdentity.AuthCenter.Local, CK-AppIdentity-Transport): its section is the
sub-section of its name (`"AuthCenter:Oidc"`, `"AuthCenter:Passkey"`), that its constructor reads, and the AuthCenter
creates the family of each local Authentication Center. **A scheme is available only through an enabled family and its
registered login provider:** the "Basic" scheme needs the "Password" option (CK.AppIdentity.AuthCenter.Password), the
"Weak" scheme the "Weak" option (CK.AppIdentity.AuthCenter.Weak). An option holds the family only, never the provider
(the provider is the backend's: CK.DB.User.UserPassword, CK.DB.Actor.WeakActor...). The configuration of the schemes
doesn't change.

**Detect:** `AuthCenterOidcFeatureDriver`, `AuthCenterPasskeyFeatureDriver`, `AuthCenterOidcConfiguration`,
`AuthCenterPasskeyConfiguration`, `IAuthCenterSchemeConfiguration`, `LocalAuthCenter.GetSchemeSettings`; the keys
`"AuthCenterOidc"` or `"AuthCenterPasskey"` in a configuration; an AuthCenter application (it references
CK.AppIdentity.AuthCenter.Local) that references a login provider (CK.DB.User.UserPassword, CK.DB.Actor.WeakActor) without
its family.

**Do:**
0. **An AuthCenter references the families of its login methods:** CK.AppIdentity.AuthCenter.Password for "Basic" and
   CK.AppIdentity.AuthCenter.Weak for "Weak" (from Auth3.Auth3.App, CK-Sample-AspNetAuth):

   ```xml
   <PackageReference Include="CK.AppIdentity.AuthCenter.Password" Version="4.0.0-0.uc..." />
   <PackageReference Include="CK.AppIdentity.AuthCenter.Weak" Version="4.0.0-0.uc..." />
   ```

   A test that lists the types adds `typeof( Password.AuthCenterPasswordOption )` and `typeof( Weak.AuthCenterWeakOption )`;
   `AddAuthCenterApplication` (CK.Testing.Engine.AppIdentity.AuthCenter) brings both.
1. **A test that lists the types of the family** lists the option instead (from CK.AppIdentity.AuthCenter.Tests):

   ```csharp
   engine.FirstBinPath.Types.Add( typeof( Oidc.AuthCenterOidcOption ), typeof( Oidc.AuthCenterOidcHttpClient ) );
   engine.FirstBinPath.Types.Add( typeof( Passkey.AuthCenterPasskeyOption ), typeof( Passkey.AuthCenterPasskeyHandlers ) /* ... */ );
   ```

   A test without engine registers the option: `services.AddPartyComponentOptions( typeof( Oidc.AuthCenterOidcOption ) )`
   (CK.Testing.AppIdentity), with `services.AddSingleton<Oidc.AuthCenterOidcHttpClient>()`.
2. **A family is opt-in** (U48): the AuthCenter's section lists the families that it uses (`"AuthCenter": { "Password":
   true, "Oidc": { ... } }`); a `"AuthCenterOidc": false` (or `"AuthCenterPasskey": false`) is removed.
3. **A family of its own** is an option of the AuthCenter that creates the family (from CK.AppIdentity.AuthCenter.Oidc):

   ```csharp
   [PartyFeatureOption( "Oidc" )]
   [ConfigurationSecret( "Party:*:ClientSecret" )]
   public sealed class AuthCenterOidcOption : IPartyComponentOption<LocalAuthCenterFeatureDriver>, IAuthCenterSchemeFamilyOption
   {
       public AuthCenterOidcOption( IConfiguration? configuration, AuthCenterOidcHttpClient http )
       {
           _http = http;
           Schemes = OidcSchemeOptions.Read( configuration );
       }

       public IAuthCenterScheme CreateFamily( IActivityMonitor monitor, ILocalParty local ) => new AuthCenterOidc( Schemes, _http.Client );
   }
   ```

   Its constructor reads its section (null when it is absent) and throws on an invalid value (U8); its feature driver and
   its `IAuthCenterSchemeConfiguration` are removed.

**Behavior:**
- The families are created for every local Authentication Center, the dynamic tenants included, right after its
  `LocalAuthCenter`; `LocalAuthCenter.SchemeFamilies` lists them as before.
- **A scheme without an enabled family is not available:** `IGetLoginSchemesQCommand` lists the schemes of the enabled
  families whose provider is registered (nothing without a local AuthCenter), and the login of any other scheme fails with
  `"Authentication.UnknownScheme"`. `"AuthCenter": { "Password": true }` (or `"Weak"`, `"Passkey"`, `"Oidc"`, `true` or
  its section) turns a login method on for a party: a family is opt-in (U48). The password management commands are not affected.
- An invalid section of a family fails the setup of the party ("Unable to create the option 'AuthCenter:Oidc': ..."),
  a sub-section of the AuthCenter that is not an option of an installed package is still an error.

**Check:** no type of the Detect list is left; the scheme listing shows the same schemes (an AuthCenter without the
"Password" family no longer lists "Basic").

## U22. The payload of the "Oidc" login provider is an `IOidcLoginPayload`

The OpenID Connect scheme family (CK.AppIdentity.AuthCenter.Oidc) fills the payload of the "Oidc" login provider through
a contract: `IOidcLoginPayload` (CK.AuthenticationInfo.Oidc, CK-Auth-Abstractions), no more by reflection on its
`SchemeSuffix`, `Sub` and `Claims` properties. CK.DB.User.UserOidc's `IUserOidcInfo` implements it.

**Detect:** an `ILoginProvider` whose `ProviderNames` contain "Oidc", other than the one of CK.DB.User.UserOidc (a
test provider, a provider of its own).

**Do:** its payload implements `IOidcLoginPayload` (a reference to CK.AuthenticationInfo.Oidc). From
CK.Testing.Engine.Cris.Authentication (CK-Cris):

```csharp
public sealed class FakeOidcPayload : IOidcLoginPayload
{
    public string SchemeSuffix { get; set; } = "";
    public string Sub { get; set; } = "";
    public string Claims { get; set; } = "";
}
```

A Poco payload declares it as a base interface: `public interface IUserOidcInfo : IPoco, IOidcLoginPayload` (its
properties are declared `new`).

**Behavior:**
- The start of an Oidc login fails when there is no "Oidc" login provider or when its payload is not an
  `IOidcLoginPayload`: the user is never sent to the identity provider (the code is not consumed for nothing).
- The `Claims` are always set (a JSON object, empty when not provided).

**Check:** an Oidc login completes.

## U23. The deployments

A solution with a central configuration (U16) may describe its deployments: its `ckonf.json` is the development one
(`#Dev`), each other deployment is a folder of its `Deployment` folder (next to the central `ckonf.json`), an overlay of
it. It is new: a solution without `Deployment` folder is unchanged.

**Detect:** a solution whose configurations of another environment are kept by hand (an `appsettings.Production.json`,
a copy of the `ckonf.json`).

**Do:**
1. **A deployment is a folder whose name starts with `#`** (its environment); the folders above it are its domain
   (none: the central domain). Its `ckonf.json` is a JSON Merge Patch (RFC 7396) of the central configuration: an object
   merges, `null` removes, any other value (an array included) replaces. From CK-Sample-AspNetAuth's
   `Deployment/#Production/ckonf.json`:

   ```jsonc
   {
     "AppContexts": {
       "Auth3": {
         "RealObjects": { "SqlServer": { "DefaultDatabaseConnectionString": { "$SECRET": "Auth3:Database" } } },
         "App": { "Defaults": { "Transport": { "ListeningAddress": { "tcp": "0.0.0.0:37300" } } }, "Demo": null }
       },
       "Front": { "App": { "Local": { "HttpEndpoint": { "Urls": "http://*:5300" } } } }
     },
     "Links": [ { "From": "$Front", "To": "$Auth3", "Link": { "AuthCenterRemote": true, "Address": "tcp:auth3.sample.example.com:37300", "KeyManagement": { "AutoTrustKey": "Never" } } } ]
   }
   ```

   `"$BASE": "#Production"` overlays another deployment instead of the central configuration. `"Domain"` and
   `"Environment"` can't be written (the path gives them); `Deployment/#Dev`, a path that spells the central domain and
   a `.` in a domain part are errors; `Deployment/Assets`, the folders whose name starts with `.` and the folders without
   a `#` folder below them are ignored.
2. **Mark what each deployment must write itself** in the central configuration: `"$PER_DEPLOYMENT"` on any object, an
   array of patterns relative to it (from CK-Sample-AspNetAuth's `ckonf.json`):

   ```jsonc
   "App": {
     "$PER_DEPLOYMENT": [ "Demo", "Local:MailSender", "Local:AuthCenter:Passkey:RpId" ],
     ...
   },
   "$PER_DEPLOYMENT": [ "Links:[*]:Link:KeyManagement:AutoTrustKey" ],
   ```

   The packages declare theirs: `[ConfigurationPerDeployment( "Party:Urls" )]` on a configurable type (the HttpEndpoint
   feature), `[ConfigurationPerDeployment( "Party:ListeningAddress" )]` (the Transport feature), the address of a link
   (the AppIdentity engine: `[assembly: CentralConfigurationKey( "Links", PerDeployment = ["[*]:Link:Address"] )]`), the
   address of a remote written in the `Parties` of an App (the AppIdentity engine:
   `[assembly: ConfigurationPerDeployment( "Remote:Address" )]`, a property of the parties of a kind), the size of a
   fleet (the App builder), and `AppConfiguration.AddPerDeploymentKey( path )` for a reader of its own.
3. **Commit the `ckonf.merged.json`** that the builders write next to each overlay (a build impact of the first build:
   `ckli build --build-impacts commit`).

**Behavior:**
- Every builder run merges the deployments and writes their `ckonf.merged.json` when it changes (its first line lists its
  sources); the markers are build inputs, removed from every projection and from the merged files.
- A value per deployment that a deployment inherits (from the central configuration or from its base) instead of writing
  it in its own overlay (`null` counts) fails the build: "The deployment '#Production' inherits "...": a value per
  deployment is written by the deployment itself". An array or a `null` of the overlay writes everything below it.
- CKli warns that a `Deployment` folder without `GenerateAssets.cs` is ignored by its build: the assets of the
  deployments are U25.

**Check:** the build succeeds; each deployment folder has its `ckonf.merged.json`, committed.

## U24. The name of an App is its party name, its projects carry the domain of the solution

In a solution with a central configuration (U16), the name of an App is its party name (`"$Front"`), possibly after the
segments of its domain relative to the `"Domain"` (`"Customers.$Acme"`: the party `$Acme` of `{Domain}/Customers`).
Its projects are named after the domain of the solution, without its optional `"GlobalDomainPrefix"`, then the App name
without the `$` (`Auth3.Front.App`, `Auth3.Front.Host`): an assembly name is global, it carries the identity of the
solution. The Builder is named after its AppContext (U30), not after an App.

**Detect:** a central `ckonf.json` with a `"Domain"`; App names without `$`; `.App`/`.Host` projects whose name is not
`{RelativeDomain}.{Party}` (the build fails: "The project folder ... of the App ... doesn't exist (by convention: ...)").

**Do:**
1. **Optionally, choose a `"GlobalDomainPrefix"`** in the central `ckonf.json` (only there: a deployment can't write
   it): the `"Domain"` or a prefix of it (whole parts), left out of the project names. From CK-Sample-AspNetAuth:

   ```jsonc
   "Domain": "Sample/Auth3",
   "GlobalDomainPrefix": "Sample",
   ```

   The projects of `$Front` are then `Auth3.Front.App` and `Auth3.Front.Host`; with the whole domain as prefix, they are
   `Front.App` and `Front.Host`.
2. **Rename the `.App` and `.Host` projects** to these names (the folders and the `.csproj` files, the
   `ProjectReference`s, the `.slnx`, the assembly qualified names of the configuration
   (`"CK.Sample.Front.IFrontInfoQCommand, Auth3.Front.App"`), the tests that load a host
   (`Assembly.Load( "Auth3.Front.Host" )`), the `launchSettings.json` profiles), in the `"RootPath"` of their AppContext.
   `"AppProject"` and `"HostProject"` (relative to the `"RootPath"`) depart from the convention.
3. **Delete the old manifests** of `#Dev/Parties` (named after the Host projects: `Auth3.Front.Host.json`); the build
   writes the new ones.

**Behavior:**
- An App whose explicit `FullName` (or `PartyName`) is not its party in its domain is an error. A fleet's name is its
  party without the placeholder (`"$Worker"` for `$Worker-{Name}`); the placeholder of the fleet App in its templates
  is its party without `$` (`{Worker.Name}`).
- Without `"Domain"`, the projects are named after the App alone (`Front.App`).

**Check:** the build succeeds; the `FullName`s of the projected `ckonf.json` are unchanged.

## U25. The assets of the deployments

The deployments of U23 are built: CKli runs `Deployment/GenerateAssets.cs` after the build of the repository (the
version as its argument), and the assets of each deployment are part of the release: one per App by default
(`Production-Auth3.Front.zip`, a zip of `Deployment/Assets/Production-Auth3.Front`), one per deployment with
`"Deployment": { "SingleZipAsset": true }` (`Production.zip`, a folder per App in it). CKli runs it on demand (`ckli build --with-assets`, and always for `ckli publish`). It is new: a solution without
`GenerateAssets.cs` is unchanged.

**Do:**
1. **Write `Deployment/GenerateAssets.cs`** (CK.AppDeployment, a package of CK-AppBuilder):

   ```csharp
   #:package CK.AppDeployment@37.0.1-0.uc.0.ci.4
   return await CK.Setup.AppDeployment.RunAsync( args );
   ```

   CKli upgrades the `#:package` version (CKli 0.55) and runs the script with the local feed.
2. **Write `Deployment/.gitignore`** with `Assets/` (CKli creates it otherwise: a build impact).
3. **Choose the deployed AppContexts** when not all of them can be deployed: an AppContext whose engine sets up a
   database at build time (the "SqlServer" real object) fails in the build of a deployment. From CK-Sample-AspNetAuth's
   `Deployment/#Production/ckonf.json`:

   ```jsonc
   "Deployment": {
     "AppContexts": [ "Front", "Admin", "Worker", "Worker2" ],
     // The MSBuild properties of the publication of the hosts (applied as-is), then the ones of an App over them.
     "Publish": { "RuntimeIdentifier": "linux-x64" },
     "Apps": { "$Worker2": { "Publish": { "SelfContained": true, "PublishSingleFile": true } } }
   },
   ```

   `"Publish"` is not modeled: any MSBuild property (`RuntimeIdentifier`, `SelfContained`, `PublishSingleFile`,
   `PublishTrimmed`, `PublishAot`, `InvariantGlobalization`...), a string, a number or a boolean; MSBuild and the SDK
   report the rest at publish. An App's empty value resets a property (the SDK default); a deployment removes an
   inherited one with `null`. In the central configuration, the `"Deployment"` key holds the defaults of every
   deployment. AOT and trimming are not expected to work yet (the stack uses run-time reflection).
4. **Write the size of each fleet** in each deployment (`"InstanceCount"`, `"Instances"`, `"MaxInstanceCount"` are values
   per deployment: inherited, they fail the build):

   ```jsonc
   "Worker": { "App": { "InstanceCount": 3, "MaxInstanceCount": 6 } },
   ```
5. **Add packages to a deployed App** when a deployment needs what the App of the solution doesn't have (a desktop
   packaging, U31): the deployment names them, `GenerateAssets.cs` gives their versions. From CK-Configurator:

   ```jsonc
   // Deployment/#Production/ckonf.json
   "Deployment": { "Apps": { "$Configurator": { "Packages": [ "CK.Ng.AppHost.DesktopNgApp" ] } } }
   ```

   ```csharp
   // Deployment/GenerateAssets.cs
   #:package CK.AppDeployment@37.0.1-0.uc.1.ci.22
   //ck-package CK.Ng.AppHost.DesktopNgApp@0.0.1-0.uc.0.ci.5
   return await CK.Setup.AppDeployment.RunAsync( args );
   ```

   `"Packages"` lists package identifiers only (a version is an error). A `//ck-package Name@Version` line is a comment
   for `dotnet` (nothing is restored for the script) and a package reference of the solution for CKli 0.61 or later:
   it orders the builds, is upgraded to the World's version, and a new version of the package triggers a build. A
   listed package without its line is an error, so is a line without version. The App must discover its folder: an App
   with `"Assemblies"` or `"Types"` can't receive packages (an error).

**Behavior:**
- For each deployment and deployed AppContext, CK.AppDeployment copies its Builder and the hosts of its Apps (the files git
  tracks) in `Deployment/.build/{AssetName}/` (ignored by git; `#Production` is `Production`, `Paris/Shop/#Staging` is
  `Paris.Shop.Staging`), the copied builder builds the deployment (`ckonf.deployment.json`: its `ckonf.json` is the
  projection of the merged configuration, its `.App` projects are the originals), and each host is published
  (`dotnet publish -c Release`) in `Deployment/Assets/{AssetName}-{App}` (or `{AssetName}/{App}` with
  `"SingleZipAsset"`: the App name, without `.Host`). Its publication properties are written in a
  `<PropertyGroup>` of the copied host project (not on the command line: the generated builder runs on the build
  machine). The manifest written by the builder (`$StObjGen/Deployment.manifest`) is added, with the version, to the
  `CK.AppHost.Published.json` of the published host (`"Deployment"`): the full name, the version, the deployment, the
  publication properties, the names of the secrets the host needs, its values per deployment. The manifest of
  a fleet lists its instances (`"Instances"`): each configured one with its full name (`Sample/Auth3/$Worker-1/#Production`),
  its start arguments (`--Instance=1`) and its values per deployment resolved, and the indexes of the dynamic ones of an
  Opened fleet (`"Dynamic": { "From": 4, "To": 6 }`). A fleet is one published host: the platform starts one process per
  instance.
- An App to which the deployment adds packages is built from a wrapper project (`{App folder}/{App folder}.Deployment.csproj`
  next to the generated builder, named like the original folder so that the BinPath keeps its name): it references the
  original `.App` project and the added packages, the generated builder and host reference it instead of the original
  (`CentralDeployment.GetAppProjectFolder`). What an added package does is its own: its types, its aspects, its
  `buildTransitive` MSBuild files.
- The remote templates of the links to a fleet follow its size (copied from the same merged configuration).
- A secret handle of a fleet App may use its placeholders (`{ "$SECRET": "Worker:{Name}:Key" }`: a secret per
  instance, resolved with the instance at start): the build checks the name of each instance, the manifest lists the
  names of each instance (`"Secrets"` of each configured one). A secret that the build itself needs has no placeholder.
- The build of a deployment never reads a secret that is not burnt (`GenContext.IsDeploymentBuild`, U46), never writes
  in `#Dev`, never sets up a database.
- A published host carries its real `InformationalVersion` (`{version}/{commit}/{date}`, as CKli builds).
- The `Address` of a remote may be a host name (`tcp:auth3.sample.example.com:37300`, `mtls:` too): it is resolved when
  connecting, at each connection. A `ListeningAddress` stays an IP address (a host name is an error).
- A host built for a deployment burns the full name of its party: its environment (`Production`) is the .NET environment
  of the host unless `--environment`, `DOTNET_ENVIRONMENT` or `ASPNETCORE_ENVIRONMENT` gives one. At start, a `#Dev`
  party in a host that is not in Development is a warning; another party in a host in Development is an error.
- The client applications are built by the publication of their host and published with it: the builder writes
  `$StObjGen/Clients.props` (the TypeScript engine), the publish target of CK.TS.AspNet.Clients runs the yarn `build`
  script of each one (`ng build`) and publishes its output at the same relative path (`Clients/App/dist/App/browser`).
  `node` must be on the path; `CKClientsPublish=false` opts out. The development build doesn't change.
- Every publication of a host writes `CK.AppHost.Published.json` next to its executable (the effective `"Publish"`
  properties: the `Executable` to start, `RuntimeIdentifier`, `SelfContained`, `PublishSingleFile`...), without the XML
  documentation of its assemblies and packages (`PublishDocumentationFiles` and `PublishReferencesDocumentationFiles`
  default to false). A published host uses its own folder as its
  content root, whatever the directory it is started from, unless `--contentRoot`, `DOTNET_CONTENTROOT` or
  `ASPNETCORE_CONTENTROOT` gives one, and logs its version and its deployment at start. A host of the base SDK (a
  worker) publishes its `appsettings.json` too. A self-contained host may reference its builder (CK.AppHost turns off
  the SDK check NETSDK1150: the reference only orders the builds).

- The manifest of a deployed host (in `CK.AppHost.Published.json`, under "Deployment", and per configured instance of a
  fleet) lists the names of its required secrets ("Secrets") and of its optional ones ("OptionalSecrets").

**Check:** `ckli build --with-assets` produces the assets of each deployment (`$Local/Assets/{Repo}/{Version}/Production-Auth3.Front.zip`...); a
published host starts in the environment of its deployment.

## U26. The pre-authorized enlistment ticket

**What changes:** an operator who expects a party (a deployed host, an instance of a fleet) opens an enlistment ticket
for it; the party starts with it and the Authentication Center trusts its key at once: no approval code, no pending
approval. It replaces the anchors file of a deployment (the ticket carries the anchor of the center).

**Why:** a deployed party can't show an approval code to an operator, and its first start must anchor its center: the
ticket does both, and while it is open nobody else can enlist under the expected name.

**Migration:**
1. Nothing to change in the code: CK.AppIdentity.AuthCenter.Enlistment (on the center) holds the tickets
   (`AuthCenterEnlistmentTickets`, the `IEnlistmentTicketAuthority` of the transport), the approval page
   (CK.Ng.AppIdentity.Enlistment) opens them ("Expect a party"), `ckey ticket open|list|revoke` too on the center.
2. In a deployment, the expected party reads its ticket from `Local:KeyManagement:EnlistTicket`, a secret: give it as an
   optional handle (U20), the ticket is needed at the first start only:

   ```jsonc
   "KeyManagement": { "TrustAnchors": null, "EnlistTicket": { "$SECRET?": "Enlist:Worker2" } }
   // a fleet: { "$SECRET?": "Enlist:Worker-{Name}" }
   ```

   The operator gives `Secrets__Enlist__Worker2=ckt1....` (or the vault's `Secrets:Enlist:Worker2`) at the first start.
3. In a deployment where no key is trusted on first use (`"AutoTrustKey": "Never"`), every party linked to the
   Authentication Center takes a ticket this way, the party that hosts the approval page included. Its ticket comes
   first: it is opened with `ckey ticket open <FullName>` on the center's machine (the page isn't running yet); the next
   ones are opened on the page. The ticket replaces the anchors of the parties: the center trusts the key that proves
   it, and the party anchors the center from it.

**Behavior:**
- A ticket is a one-time P-256 key (`EnlistTicket`, `ckt1.` + base64url): the center keeps its public key only (one
  json file per ticket in its local store "EnlistTickets"), the text is shown once. Its lifetime is 1 day by default,
  7 days at most. Opening, listing and revoking require the Critical level (forwarded to the center by any party).
- The ticket anchors its center at the checkpoint it carries (a different configured anchor of the center is an error).
- The proof travels in an optional field of the initial message of the transport (all the parties of a System use the
  same transport version): the id and a signature over the full name, the identity checkpoint, the holder and the
  ephemeral key of the connection. The center trusts the key at once and marks the ticket used.
- While a ticket is open for a party, a key presented without a valid proof is refused (no pending approval).

**Check:** open a ticket on the approval page, start the expected party with it: it is trusted without a code, the
ticket is listed as used.

## U27. The routes are gone: a System is a star around its Authentication Center

**What changes:** the parties announce no routes any more. Every party that designates an Authentication Center is linked
to it; a command for a party that is not a remote goes through the center (the hub, `IPartyRelay`): at most
[party, center, target]. What a route carried is a fact read where it is needed: the approval page is the client
application with the `"Enlistment"` fact (`[PartyClientFact( "Enlistment", ... )]`), the center reads it from the
descriptions of its remotes and states its URL (`EnlistmentUrlStatement`); the pending approvals and the instances are
asked through the hub (`[Internal] IGetHeldEnlistmentQCommand`), no more collected along a route.

**Why:** the routes served an arbitrary topology (announced, computed and propagated by every party, authorized against
hijacking by `RouteHosts`). In a star, they computed nothing; the center already knows every identity: nothing to hijack.
A large System will add delegates of the center (the AuthCenterProxy), never routes.

**Detect:** `RouteHosts` in a configuration (`"Transport:RouteHosts"`, `"AuthCenter:RouteHosts"`, a `$PER_DEPLOYMENT`
pattern); `PartyDescription.Routes`, `Collected`, `FindRoute`, `PartyRoute`, `CollectedItem`, `HostRoute`, `Collect`,
`ContributeDerivedDescription`/`DerivedBuilder`; `IPartyRoutedCommand.RouteName`/`Destination`,
`PartyRoutedCommandSender.SendAsync( ..., routeName, ... )`; `AuthCenterFeature.RouteName`; `IAuthorizeRouteHostCommand`;
`IApprovePartyCommand.Routes`, `IPendingApproval.Routes`.

**Do:**
1. Remove the `RouteHosts` (and its `$PER_DEPLOYMENT` pattern): nothing replaces it, the approval page is found from its
   fact.
2. Link every party that designates an AuthCenter (`Local:AuthCenterRemote:Party`) to it: the center must be one of its
   remotes.
3. A driver that contributed to the second phase of the description contributes in `ContributeDescription` (the
   description has one phase: `PartyDescription.Builder.Build()`).
4. A routed command is sent along a path: `PartyRoutedCommandSender.SendToAsync( monitor, services, origin, command,
   destination )` (a direct remote, otherwise through the hub) or `SendAlongPathAsync`.

**Behavior:**
- A `RouteHosts` key is an unknown key of the "Transport" or "AuthCenter" model (U32: a warning in `#Dev`, an error
  elsewhere); an AuthCenter designated by `Local:AuthCenterRemote:Party` that is not a remote of the party fails the
  setup.
- Several approval pages among the remotes of the center: an error of the center (`SecurityCritical`), no page is stated.
- A holder accepts an approval countersigned by its AuthCenter (without AuthCenter: from itself or a direct remote that
  serves the approval page). The removal of an instance (`IRemoveHeldPartyInstanceCommand`) requires the operator at the
  Critical level: without AuthCenter, only a page served by the holder removes it.
- The descriptions, the initial message of the transport and the signed System list lose their route parts (the wire
  format changes: all the parties of a System use the same version).

**Check:** the sample: the Admin is the approval page without configuration; a Worker waiting on Auth3 is approved from
the Admin through Auth3. The references are CK-AppIdentity-Transport's `EnlistmentPageTests` and `EnlistmentTests`.

## U28. The DataProtection key ring is in the store of the party

**What changes:** the DataProtection key ring of a process (it protects the identity key files, the encryption keys of
the parties and what ASP.NET protects) is in the private store of the root party, `-Local/DataProtection-Keys`, no more
in the folder of the account (`%LOCALAPPDATA%\ASP.NET\DataProtection-Keys`, `~/.aspnet/DataProtection-Keys`). Its
encryption at rest: the secret `Local:KeyManagement:KeyRingKey` of the root party, otherwise the CNG store
(CK.AppIdentity.KeyManagement.Cng: the TPM), otherwise DPAPI on Windows, otherwise none (a warning outside `#Dev`).

**Why:** the folder of the account is shared by all its applications, unencrypted on Linux, and absent when the account
has no profile (a container, a service account): ASP.NET then keeps the ring in memory and a restart loses the identity
of the party. The store of the party is where its identity is.

**Detect:** a `#Dev/Store` (or a deployed store) created before this version: its key files were protected by the ring of
the account. A host that calls `PersistKeysTo...` or `ProtectKeysWith...` keeps its choice (nothing to detect).

**Migration:**
1. In development: delete `#Dev/Store` (or the store of the parties that don't start) and start again: new identities,
   new pins, new enlistments. A party that can't open its keys says why ("Its key ring may have changed").
2. In a deployment on Linux (or in a container), encrypt the ring with a secret key, the base64 of 32 random bytes:

   ```jsonc
   "Local": { "KeyManagement": { "KeyRingKey": { "$SECRET": "KeyRing" } } }
   ```

   To change it, give the new key as `KeyRingKey` and the old one as `KeyRingPreviousKey` (a secret too): the existing
   keys of the ring stay readable. A secret can be a file: CK.AppHost reads `$CREDENTIALS_DIRECTORY` (systemd) and
   `$CK_SECRETS_DIRECTORY` (a mounted secret volume), one secret per file (`__` separates the segments of its name). On
   Linux with a TPM, bind the key to the machine with a systemd credential:

   ```
   head -c 32 /dev/urandom | base64 -w0 | systemd-creds encrypt --with-key=tpm2 --name=KeyRing - /etc/credstore.encrypted/KeyRing
   # In the unit of the service:
   LoadCredentialEncrypted=KeyRing
   ```
3. On Windows with CK.AppIdentity.KeyManagement.Cng, nothing to do: the ring is protected by the provider of the root
   party (its `CngKeyStore` option), bound to the computer as the identity keys are.

**Behavior:**
- The protection is chosen at the first use of the ring; each file records it: a change applies to the new keys of the
  ring (one every 90 days), the existing ones stay readable as long as their protection is available.
- An invalid `KeyRingKey` or `KeyRingPreviousKey` fails the start.
- The ring and the identity key files are in the same store: a copy of the store gives the keys away unless the ring is
  encrypted (a secret key kept apart, the TPM, or DPAPI on the same computer and account).

**Check:** start a party: `-Local/DataProtection-Keys/key-*.xml` is in its store; with `KeyRingKey`, the file's
`decryptorType` is `SecretKeyXmlDecryptor`; nothing new in the folder of the account.

## U29. A section can be a configuration model

A configurable type (a configurable real object (U44), a singleton of an App (U40), a feature driver, a client feature, an option of a feature driver
or of a client feature) can receive its configuration as a **model**: a class whose properties are the keys of its section, read and validated for it, and
described as a JSON Schema for the tools (the configurator shows it). A type that reads its `IConfiguration` keeps
working: nothing has to change.

**Detect:** an option whose constructor reads the keys of its section by hand (`configuration["Key"]`,
`configuration.GetSection( ... )`, a `Read( IConfiguration )` helper that throws on an invalid value); a feature driver
that reads its section in its setup (`LocalConfiguration.Configuration.TryGetSection( "XXX" )`); a client feature driver
whose `Create` reads its section; an `"AuthCenter": { "Oidc": { "<Scheme>": { ... } } }` (the schemes are now in
`"Schemes"`); a `"MailSender": { "MailKit": { "<Sender>": { ... } } }` (the senders are now in `"Senders"`), a MailKit
`"UseSsl"`; a `MailSenderOption.ReadNamedSenders` or `MailKitOption.Read` call.

**Do:**
1. **Reference CK.ConfigurationModel** (CK-ConfigurationModel, the `explo/uc` line) in the project that declares the
   model, unless it comes through another reference (CK.AppIdentity and CK.AppBuilder bring it).
2. **Declare the model:** a public class that implements `IConfigurationModel` (CK.Abstractions, namespace `CK.Core`, U42)
   with a parameterless constructor. Its keys are its public
   properties, declared or inherited, with a setter or an `init` accessor: `required` is required, nullable is optional, an initializer is the
   default; a get-only property is a derived member, not a key. An optional `IConfigurationModel.Validate( IConfigurationValidationContext )`
   (the `Path` of the section, `Error` and `Warn`, messages in the invariant culture) reports what the types can't say. From CK.AppIdentity.AuthCenter.Passkey (CK-AppIdentity-Transport):

   ```csharp
   public sealed class AuthCenterPasskeyOptionConfiguration : IConfigurationModel
   {
       public string? RpId { get; init; }

       public string? RpName { get; init; }

       public TimeSpan Timeout { get; init; } = TimeSpan.FromMinutes( 5 );

       public string? NormalizedRpId => RpId?.Trim().ToLowerInvariant();

       public string? EffectiveRpName => RpName ?? NormalizedRpId;

       public void Validate( IConfigurationValidationContext context )
       {
           var rpId = NormalizedRpId;
           if( rpId != null && (rpId.Length == 0 || Uri.CheckHostName( rpId ) != UriHostNameType.Dns) )
           {
               context.Error( $"'{context.Path}:RpId' must be a domain name (\"example.com\" or \"localhost\"), without scheme nor port." );
           }
           // ...
       }
   }
   ```

   The supported property types: a basic value (string, bool, int, long, double, decimal, an enum by name, `TimeSpan`,
   `Guid`, `Uri`), a nested model, a list (an array, `IReadOnlyList<T>`, `IReadOnlyCollection<T>`, `IEnumerable<T>`) of
   values or models, a dictionary by name of models or of values (`IReadOnlyDictionary<string, TModel>`,
   `IReadOnlyDictionary<string, TimeSpan>`), an opaque `IConfiguration`. A model is a class: a section whose keys are
   names (the schemes of an option) is a dictionary property of it (`"Oidc": { "Schemes": { ... } }`), never the section
   itself.
   A secret read before the handles are resolved (a configurable real object: the build reads the configuration files)
   is a `[ConfigurationSecret]` property of type `ConfigurationSecretValue` (CK.Abstractions): a value, or the name of
   the secret of its handle (`IsHandle`, `SecretName`); the build-time reading resolves it (U46). At run time the
   handles are resolved: a secret is a `string` (its `Value`).
   An unsupported property type is an error of the engine run (a modeled option) or of the App build (a configurable
   real object).
   The level of a property (`[Compile]`, `[Init]` by default, `[Run]`: U18), `[ConfigurationSecret]` and
   `[ConfigurationPerDeployment]` (CK.AppBuilder.Abstractions) also decorate the properties of a model (without a path).
3. **Receive it: a configurable type has one configuration, designated by its constructor.** The option
   takes a parameter of the model type in its public constructor, instead of the `IConfiguration`: nothing else names
   the model. The option always receives a model: without a section, it has its defaults. From
   CK.AppIdentity.AuthCenter.Passkey:

   ```csharp
   [PartyFeatureOption( "Passkey" )]
   public sealed class AuthCenterPasskeyOption : IPartyComponentOption<LocalAuthCenterFeatureDriver>, IAuthCenterSchemeFamilyOption
   {
       public AuthCenterPasskeyOption( AuthCenterPasskeyOptionConfiguration configuration, IServiceProvider services )
   ```

   A type that is a model is its own model (a `[ConfigurationSection]` singleton: `GlobalizationConfiguration`, U40; a
   configurable real object: `SqlServerConfiguration`, U44).
   The constructor has at most one parameter whose type is a model, and the type then has one
   public constructor; a real object is configurable only as its own model (U42)
   (`ConfigurationOwner.TryGet` of CK.ConfigurationModel says what a type has, for the engines and the tools).
4. **A feature driver** (one driver for all the parties, a model per party) designates its model by its base class,
   `ApplicationIdentityFeatureDriver<TModel>` or `ApplicationIdentityStaticFeatureDriver<TModel>` (CK.AppIdentity), and
   gets the model of a party with `GetModel( party )` (read before its setup, with its options) instead of reading its
   section. The model of an asymmetric feature is the one of its side: the Local side reads the local parties ("XXX"),
   the Remote side the remotes ("XXXRemote"). From CK.AppIdentity.HttpEndpoint (CK-AspNet):

   ```csharp
   [PartyFeature( "HttpEndpoint" )]
   // The URLs are the ones of a deployment: each one writes its own.
   [ConfigurationPerDeployment( "Party:Urls" )]
   public sealed class HttpEndpointFeatureDriver : ApplicationIdentityStaticFeatureDriver<HttpEndpointConfiguration>, IDevRunningStatusContributor
   ...
       var m = GetModel( ApplicationIdentityService );
   ```

   **A client feature** takes its model in its public constructor, and its driver specializes
   `ClientFeatureDriver<T, TModel>`: its `Create( monitor, client, configuration, model )` receives it. From
   CK.TS.AspNet.Clients (CK-TS-AspNet):

   ```csharp
   public HostingClientFeature( PartyClient client, ImmutableConfigurationSection configuration, HostingConfiguration model, IWebAppBuild build )

   public sealed class HostingClientFeatureDriver : ClientFeatureDriver<HostingClientFeature, HostingConfiguration>
   {
       protected override HostingClientFeature? Create( IActivityMonitor monitor, PartyClient client, ImmutableConfigurationSection configuration, HostingConfiguration model )
   ```

   **A type without model:** a feature driver specializes `ApplicationIdentityFeatureDriver` (or
   `ApplicationIdentityStaticFeatureDriver`), a client feature driver `ClientFeatureDriver<T>`: its keys are its options
   (U32).
5. **A test that reads a model** uses `ConfigurationModelReader.TryRead<T>( section, path, collector, out var model )`
   with `new UserMessageCollector( new CurrentCultureInfo( new TranslationService(), NormalizedCultureInfo.CodeDefault ) )`
   (CK.Globalization). A test without engine that registers a modeled option (`services.AddPartyComponentOptions`) or a
   modeled component (`services.AddPartyComponentDirectory`) gives it its model as the engine does.

**Behavior:**
- **One configuration per type:** two model parameters, a model parameter in one of several public constructors, a type
  that has a model and its own `[Compile]`/`[Init]`/`[Run]` properties are errors of the engine run or of the App build;
  a party component (a feature driver, a client feature, an option) is configured by a model only, never by its own
  properties. Two types may share a model class.
- **The `[Compile]` values of a model are burnt** (U18): the build reads them, the run time model gets them from the
  generated code; the host's `appsettings.json` doesn't have them.
- **Key by key:** each key is taken from the nearest level that has it: the option's section in the party, then in each
  `"Defaults"` above it (a nested model key by key, a dictionary entry by entry, a list as a whole). A configurable real
  object has only its own section. A list of values also accepts a comma separated string (`"ActiveCultures": "fr, en"`).
- **Every error is reported, then the creation fails:** an unknown key at any level (the names of the owner's options are
  not unknown keys of a feature), a missing required key, a value that can't be converted (the invariant culture:
  `"00:05:00"` for a `TimeSpan`), then `Validate`. A modeled option that fails fails the setup of the party, a
  configurable real object fails the build.
- **The description of a model** is read by reflection at build time (the App builder, the engines, the configurator); at
  run time, the options engine generates it with the creation of the model (no reflection: an `[UnsafeAccessor]` calls
  its constructor and its `init` setters, so its initializers are its defaults). A type that is not a model (not a
  concrete class that implements `IConfigurationModel`, an unsupported property type, no parameterless constructor, not public for an option) fails the
  engine run or the App build with the reason.
- **A configuration key with a value and keys** (`"HttpEndpoint": "true"` and `"HttpEndpoint:Urls"` from two sources) is a
  section: its keys are read.
- The "Passkey" option of the AuthCenter: its configuration (`"RpId"`, `"RpName"`, `"Timeout"`) doesn't change; the
  scheme is available when an `"RpId"` is configured (and an `IPasskeyStore` registered); an `"RpName"` without
  `"RpId"`, and an unknown key of its section, are now errors.
- The models of the packages (their keys don't change, except Oidc's): "HttpEndpoint" (`HttpEndpointConfiguration`:
  `Urls`, `Kestrel`, `DefaultEndpoint`), its options "InProcess" and "ForwardedHeaders", the "DesktopNgApp" option of
  "NgApp" (`DesktopNgAppConfiguration`, U31), "AuthCenter" (`AuthCenterConfiguration`: the lifetimes, `CriticalLifetimes`; read key
  by key with the `"Defaults"` of the party), its options "Oidc" (`AuthCenterOidcOptionConfiguration`: **its schemes are
  in `"Schemes"`**, each one an `OidcSchemeConfiguration`; the secret path is `"Party:Schemes:*:ClientSecret"`),
  "PasswordLost" and "UserInvitation". Their errors are the reader's (`Unknown key '<path>'`) and the models' `Validate`;
  `HttpEndpointFeatureDriver` no longer takes the `PartyComponentOptionDirectory`, nor `LocalAuthCenterFeatureDriver`
  the `IServiceProvider`.
- "MailSender" (`MailSenderConfiguration`: its `"Default"`) and its option "MailKit" (`MailKitOptionConfiguration`):
  **its senders are in `"Senders"`**, each one a `MailKitSenderConfiguration` (the keys of today, the `"Password"` is a
  secret: `"Party:Senders:*:Password"`); **`"UseSsl"` is gone**: `"SocketOptions"` (MailKit's `SecureSocketOptions`) is
  `"Auto"` by default. A `"MailKit"` option needs at least one sender. A sender kind (a `MailSenderOption`) has its own
  model; `MailSenderOption.ReadNamedSenders` and `MailKitOption.Read` are gone, `MailKitSenderOptions.SocketOptions` is
  not nullable.
- The "SqlServer" real object (`SqlServerConfiguration`, keys unchanged, U44): its connection strings are
  `ConfigurationSecretValue`.
- **Every model is validated** (its `Validate`), a nested one, an item of a list and an entry of a dictionary too, once
  its keys are read without error. A JSON `null` is not a value (`must be a value, not a section`): a key without
  default is absent.

**Check:** the engine runs (or the App builds), the owner starts (or the App builds) with its configuration, and
the configurator shows the JSON Schema of the model in the detail of the type.

## U30. A Builder manages an AppContext

An **AppContext** is what one engine run builds: its Apps (each one a process, a party) and the configurable real
objects that they share (the "SqlServer" real object: one database setup, U44). **Its Builder** (the `{Name}.Builder` project, run by
`CKomposableAppBuilder`) manages it. The central configuration (U16) keys the configuration by the AppContext, no longer
by the path of a Builder.

**Detect:** a central `ckonf.json` with `"Builders": { "Front/Auth3.Front.Builder": ... }`; a deployment with
`"Deployment": { "Builders": [ ... ] }`; the types `AppBuilderAspectAttribute`, `AppBuilderAspectOptionAttribute`,
`IAppBuilderAspect`, `IAppBuilderAspectOption`, `IAppBuilderAspectApply`, `AppBuilderConfiguration`, `CentralBuilder`,
`CentralConfiguration.Builders`/`FindBuilder`, `CentralDeployment.DeployedBuilders`; a host whose Builder is named after
it (`Auth3.Front.Host` and `Auth3.Front.Builder`).

**Do:**
1. **Key the AppContexts by name** in the central `ckonf.json` (and its deployments): `"AppContexts": { "Front": {
   "RootPath": "Front", "App": { ... } } }`. The name is letters, digits, `_`, `-` and `.` (no `$`: it is not a party);
   `"RootPath"` (optional, empty: the root) is the folder of its Builder and of the projects of its Apps, relative to
   the root, downward only; it is structural (a deployment doesn't write it).
2. **Rename each Builder** after its AppContext, in its `RootPath` (`git mv Front/Auth3.Front.Builder Front/Front.Builder`,
   its `.csproj`), with the `.slnx`, the `ProjectReference` of the hosts, the `package.json` scripts of the client
   applications that point at its `bin` folder (`ck-watch`). Its generated `ckonf.json` now has the `"AppProject"` and
   `"HostProject"` of each App (the Builder doesn't know the domain of the solution).
3. **Name the Apps after their party** (U24): the single App is the AppContext name with a `$` before its last segment
   (`"Front"`: `"$Front"`, `"CK.Ng.Admin.Sample"`: `"CK.Ng.Admin.$Sample"`); an explicit `"Name"` has its `$`
   (`"$Back1"`). The engine BinPath of an App is named after its `.App` project (`Auth3.Front`).
4. **The deployments** list the names: `"Deployment": { "AppContexts": [ "Front", "Admin" ] }`; their `"Apps"` are keyed
   by App name (`"$Worker2"`); the `ckonf.deployment.json` of a generated Builder names its `"AppContext"`; the asset of
   an App is named after its projects (`Production-Auth3.Front`).
5. **Rename the types** of the configuration (the AppContext aspects of this table are gone since: U45):

   | Was | Is |
   |---|---|
   | `AppBuilderAspectAttribute`, `AppBuilderAspectOptionAttribute` | `AppContextAspectAttribute`, `AppContextAspectOptionAttribute` |
   | `IAppBuilderAspect`, `IAppBuilderAspectOption<T>`, `IAppBuilderAspectApply` | `IAppContextAspect`, `IAppContextAspectOption<T>`, `IAppContextAspectApply` |
   | `AppBuilderConfiguration` | `AppContextConfiguration` |
   | `CentralBuilder` (`Path`, `Folder`), `CentralConfiguration.Builders`, `FindBuilder( folder )` | `CentralAppContext` (`Name`, `RootPath`, `Folder`, `BuilderFolder`), `CentralConfiguration.AppContexts`, `FindAppContext( name )`, `FindAppContextOfBuilder( folder )` |
   | `CentralProjectionContext.Builder`, `CentralApp.Builder` | `.AppContext` |
   | `CentralDeployment.DeployedBuilders`, `CentralDeploymentSettings.Builders` | `DeployedAppContexts`, `AppContexts` |
   | `GetAssetFolder( string appName )` | `GetAssetFolder( CentralApp app )` |

   The Builder keeps its names: `CKomposableAppBuilder`, `IAppBuilderContributor`, `AppBuilderContext` (one run of a
   Builder), the CK.AppBuilder packages, `CKAppBuilderRunAfterBuild`.

**Behavior:**
- **A host references the Builder of its AppContext** (CK.AppHost): any referenced `*.Builder` project, or the one that
  `CKAppHostBuilder` names; the host's name no longer gives it.
- `"Domain"` and `"GlobalDomainPrefix"` are keys of the central configuration itself (`CentralConfiguration.Domain`,
  `RelativeDomain`): CK.AppIdentity reads them from there.

**Check:** the Builders are `{RootPath}/{Name}.Builder`; the build succeeds; the configurator shows the AppContexts.

## U31. A host runs with `CKomposableAppHost.Run`; a package of the App can run it

`CKomposableAppHost.RunAsync` is gone: a host's `Program.cs` is `CKomposableAppHost.Run`, synchronous (on the main
thread of the process: a desktop window needs it on macOS), and it returns the exit code. What the process runs is
decided by the packages of the App, never by the host project: an `IAppHostRunner` (CK.AppHost) runs the host instead
of `host.Run()`. A host project is a plain executable of the base SDK.

**Detect:** `CKomposableAppHost.RunAsync` in a `Program.cs`; a host project (it references CK.AppHost) whose SDK is
`Microsoft.NET.Sdk.Web`.

**Do:**
1. **The `Program.cs` of every host** (CK.AppHost of CK-AspNet, 25.0.0-0.uc.4.ci.85 or later):

   ```csharp
   return CK.Core.CKomposableAppHost.Run( args );
   ```

   `Run` takes the command line only (the `configure` action of `RunAsync` is gone: `CKomposableAppHost.Build` keeps it,
   for the tests).
2. **Every host project is `Microsoft.NET.Sdk` with `<OutputType>Exe</OutputType>`** (the web server is the
   "HttpEndpoint" feature of the App, it brings ASP.NET Core). From CK-Sample-AspNetAuth's `Front/Auth3.Front.Host`:

   ```xml
   <Project Sdk="Microsoft.NET.Sdk">
     <PropertyGroup>
       <TargetFramework>net10.0</TargetFramework>
       <OutputType>Exe</OutputType>
       <IsPackable>false</IsPackable>
       <RootNamespace>CK.Sample.Front</RootNamespace>
     </PropertyGroup>
   ```

   CK.AppHost publishes the `appsettings.json` of the host (the base SDK doesn't). An `appsettings.Development.json` is
   read from the project folder in Development (the content root), it is not published.
3. **A World that clones the stack clones CK-AppHost-Desktop** (`Core/CKomposable/CK-AppHost-Desktop`), a new repository
   (its packages were not released before).
4. **To package an App as a desktop application** (optional): add CK.Ng.AppHost.DesktopNgApp (CK-AppHost-Desktop,
   0.0.1-0.uc.0.ci.9 or later) to the App in a deployment (U25: `"Packages"` and its `//ck-package` line), and enable
   the "DesktopNgApp" option of the "NgApp" feature of the client that the window shows (its model:
   `DesktopNgAppConfiguration`, `Title`, `Width`, `Height`). From CK-Configurator's `Deployment/#Production/ckonf.json`:

   ```jsonc
   "AppContexts": {
     "Configurator": {
       "App": {
         "Local": {
           // No port: the build makes the endpoint in process (the "Urls" of the development are removed).
           "HttpEndpoint": { "Urls": null },
           // The window shows the client application "App".
           "PartyClient": { "App": { "NgApp": { "DesktopNgApp": { "Title": "CK Configurator" } } } }
         }
       }
     }
   }
   ```

   The App of the solution stays a web application (a browser and the dev server's live reload in Development). A shell
   that shows the "Last log" and "Open folder" links loads them by name (they exist in the deployment only):
   `resolveNamedComponentTypeAsync( 'desktop-log-links' )` of `@local/ck-gen/CK/Angular/NamedComponentsResolver`,
   rendered with `NgComponentOutlet` (null when absent).

**Behavior:**
- A failure of `Run` (a missing secret, an invalid configuration, a port already in use...) is written on the standard
  error and logged, and `Run` returns 1: never an unhandled exception.
- An `IAppHostRunner` is a real object (the generated code has it before the host is built): `IAppHostRunner.ConfigureHost`
  configures the builder of the host, `IAppHostRunner.Run` runs it, `IAppHostRunner.OnBuildFailure` is called when the host
  fails to build. An App has at most one runner (the engine refuses two).
- CK.AppHost sets `CKIsAppHost` in a host project: CK.AppHost.Desktop (a package of the App) makes such a host a `WinExe`
  (no console); a Builder that references the same App keeps its console.
- With CK.Ng.AppHost.DesktopNgApp, the host is run by `DesktopNgAppRunner` (CK.AppHost.DesktopNgApp): a native window
  (InfiniFrame, tested on Windows only) shows the client whose "NgApp" enables the "DesktopNgApp" option, at
  `app://localhost/`. The window opens with the title and the size of the option (read before the host starts:
  `PartyClientFeatureDriver.TryFindOptionModels`). The endpoint of the party is in process: the build of the App
  (CK.AppHost.DesktopNgApp.Engine) projects `"HttpEndpoint": { "InProcess": true }` (an endpoint with `"Urls"` is then
  an error); two clients of an App with the option are a build error (the window shows one client). The option requires
  the "Hosting" feature of its client. The logs of the published application are in
  `{LocalApplicationData}/{Domain}-{Party}/Logs`, a failure is shown in the window, closing the window stops the host.
- A runner of your own specializes `DesktopHostRunner`: `GetWindowSettings( IServiceProvider services )` receives the
  services of the built host (not started).

**Check:** no `RunAsync` nor `Microsoft.NET.Sdk.Web` host is left; the hosts build and start. A desktop deployment
publishes a `WinExe` that opens its window.

## U32. A section is read only through its owner's model

A configuration section has one owner, and it is read only through the owner's model: never by its keys, by the owner
or by another package. A component (a feature driver, a client feature, an option) has one model (U29): its `[Compile]`
values are the ones that the build reads (U18: they are burnt, the run time model gets them from the generated code),
the others are read when the party starts. **A component without model has no configuration of its own:** its keys are
its options. The type set of a party or a client (`"Types"`, `"ExcludedTypes"`) is `TypeSetConfiguration`'s
(CK.Engine.Configuration).

**Detect:**
- In a `ckonf.json` (or a test configuration): a client's `"Hosting"` with `"RequestPath"` or `"DevServerPort"`; an
  entry of a client's or a party's `"Types"` that is an object (`{ "Name": "...", ... }`); a `"ListeningAddress"` that is
  a string or an array; a `"MetricsCsv"` or `"MetricsInfluxDb"` section; a KeyManagement local key (`TrustAnchors`,
  `EnlistTicket`, `RecoveryPublicKey`, `KeyRotationDays`, `OperationalKeyDays`, `MaxSignatureDays`, `KeyRingKey`,
  `KeyRingPreviousKey`) in a `"Defaults"`.
- In code: a feature driver or a client feature driver that reads keys of its section (`configuration["..."]`,
  `GetSection`, `TryResolveValue`... in its `Create` or its setup) instead of its model (U29); a driver that checks
  its keys (`PartyComponentOptionDirectory.IsOptionName`); `TypeScriptBinPathAspectConfiguration.ClientConfigurationKeys`; `CsvMetricsConsumerFeatureDriver`,
  `InfluxDbMetricsConsumerFeatureDriver`; `ITransportTypeService.ParseAddress( ..., ImmutableConfigurationSection )`,
  `TransportTypeAddress.Section`; `DesktopHostRunner.GetWindowSettings( IConfiguration )`.

**Do:**
1. **The request path and the dev server port of a client are its web build's:** they move from `"Hosting"` to
   `"NgApp"` (its model `NgAppConfiguration` of CK.TS.Angular, `[Compile]`: U35), `"Hosting"` keeps `"UseDist"` and its
   options (`true` without them). From CK-Sample-AspNetAuth's `ckonf.json`:

   ```jsonc
   // Before.
   "App": { "NgApp": true, "Hosting": { "RequestPath": "/", "DevServerPort": 4200 } },
   // After.
   "App": { "TypeScript": true, "NgApp": { "RequestPath": "/", "DevServerPort": 4200 }, "Hosting": true },
   ```

   The builders' generated `ckonf.json` and the deployments' `ckonf.merged.json` follow at the next build (commit them).
2. **A type of `"Types"` is its name:** an object entry of a client becomes its name; the TypeScript settings of the type
   (`TypeName`, `Folder`, `FileName`, `SameFileAs`, `SameFolderAs`) go to the `"Types"` of `"TypeScript"` (U35):
   `"TypeScript": { "Types": [ { "Name": "Acme.Thing, Acme", "TypeName": "Thing" } ] }`.
3. **Transport's `ListeningAddress` is keyed by transport type** (the address without its prefix): the entries are merged
   along the levels, the nearest winning for a type (as before); `"ListeningTypes"` excludes an inherited one.

   ```jsonc
   // Before.
   "Defaults": { "Transport": { "ListeningAddress": [ "tcp:0.0.0.0:37300", "mtls:0.0.0.0:37301" ] } }
   // After.
   "Defaults": { "Transport": { "ListeningAddress": { "tcp": "0.0.0.0:37300", "mtls": "0.0.0.0:37301" } } }
   ```

   In a test configuration: `c["Defaults:Transport:ListeningAddress:0"] = "tcp:127.0.0.1:37300"` becomes
   `c["Defaults:Transport:ListeningAddress:tcp"] = "127.0.0.1:37300"`.
4. **The Metrics consumers are options of "Metrics"** (CK-Metrics): `"MetricsCsv"` becomes `"Metrics": { "Csv": { ... } }`,
   `"MetricsInfluxDb"` becomes `"Metrics": { "InfluxDb": { ... } }` (same keys). "Metrics" is optional: a party declares
   it (`true` or its section). InfluxDB's `Token` and `Password` are secrets (`{ "$SECRET": "<Name>" }`, U20). A consumer
   of your own is an option of the feature: an `IMetricsConsumerOption` (`[PartyFeatureOption( "Name" )]`,
   its constructor receives its configuration model) whose `CreateConsumer( monitor, log, party )` creates it: the
   "Metrics" driver registers and starts it once its FasterLog is ready.
5. **A driver of your own that reads its section has a model** (an `IConfigurationModel` class, U29): the feature driver
   specializes `ApplicationIdentityFeatureDriver<TModel>` (`GetModel( party )`), the client feature takes it in its
   constructor (`ClientFeatureDriver<T, TModel>`), and it stops reading the section and checking its keys. A setting that
   was "on when its section exists" makes the feature opt-in. A setting that must be configured on
   each party (a security setting) is `[ConfigurationNoDefaults]` on the property of the model (CK.AppBuilder.Abstractions).
6. **A value read by the build** is a `[Compile]` property of the model of its component (U18). An App builder
   contributor receives the Compile view of the model (its `[Compile]` values, the others at their defaults) from the
   AppIdentity contributor (CK.AppIdentity.Engine): `DeclaredClient.GetCompileView<TModel>( featureName )`,
   `AppIdentityAppBuilderContributor.GetPartyCompileView<TModel>( app, featureName )`;
   `DeclaredClient.IsOptionEnabled( featureName, optionType )` says what the configuration enables. The
   `TypeScriptAppBuilderContributor` (CK.TypeScript.Engine) reads the "TypeScript" feature of each client; a framework's
   contributor (CK.TS.Angular.Engine for "NgApp") finds its configuration (`TypeScriptAppBuilderContributor.FindConfiguration`)
   and completes it from its own model.
7. **A transport type of your own:** `ParseAddress( monitor, typed, string path )` (the configuration path, for the
   errors), `TransportTypeAddress.Path`.
8. **A test that expects a configuration error** in a `#Dev` party sets `"StrictConfigurationMode": true` (with a store
   that only the current user can write: a store writable by other accounts is a warning, an error in strict mode).

**Behavior:**
- **The reading follows `StrictConfigurationMode`** (true unless the environment is `#Dev`): an unknown key of a section
  (a model's, or a component without model) and a value that can't be read (a wrong type, an unknown enum name) are
  errors that fail the setup in strict mode, warnings in `#Dev` (the key keeps its default). A missing required key, a
  `[ConfigurationNoDefaults]` key in a `"Defaults"` and the errors of a model's `Validate` (a value out of its range) are
  errors in every environment. "PartyClient" reads its section itself (its keys are the clients).
- **The `[Compile]` values are checked by the build** (an unknown key of the section of a feature whose model has
  `[Compile]` values is a build error), not
  projected in the host's `appsettings.json` (the feature is written `true` when all its keys are compile time keys) but
  burnt: at run time they are keys of the model, given by the generated code (a configured value that differs is
  ignored with a warning, U18).
- **"Hosting" has a run time model only** (`HostingConfiguration`: `UseDist`) and its options; a client served by its
  party has `"Hosting"`, a client that only builds (`"TypeScript"` and `"NgApp"`) is supported.
- **An option can require a feature of its client** (`[Requires<HostingClientFeature>]` on an option of "NgApp"): it is
  enabled only with it; the options of a client's features are created once all its features are created.
- **The values that fell back to a default with a warning** (Transport's `NegotiationTimeout`, KeyManagement's
  `AutoTrustKey` and `MaxClockOffset`, the key lifetimes) follow the reading: an unreadable value is a warning in `#Dev`
  (the default: 15 seconds, `Never`, 5 minutes), an error elsewhere; a value out of its range (`NegotiationTimeout` out
  of 1..600, `MaxClockOffset` out of 1..20 minutes) is an error. The key lifetimes out of their range are still clamped
  with a warning.
- **"CrisHttpSender" is optional** (CK.Cris.HttpSender): its model `CrisHttpSenderConfiguration` (`Timeout`,
  `DisableServerCertificateValidation`), its option "Retry" (`true` or its section, `CrisHttpSenderRetryConfiguration`);
  a remote that declares it is configured as before.
- **The configurator** describes the model of a type (one JSON Schema per configurable type), each key with its level (a
  `[Compile]` key is fixed by the build; a `[Compile]` secret is "burnt in the binary", its value included).

**Check:** the builders run; the parties start without "Unknown key" warnings in `#Dev`; no driver reads its section by
hand. CK-Sample-AspNetAuth, CK-Configurator (the `#Production` desktop deployment), the samples of CK-Ng-Admin,
CK-Ng-User-UserProfile, CK-Ng-Zorro-Contrib and CK-Observable-Domain, and the tests of CK-AppIdentity-Transport,
CK-Metrics and CK-Cris-TypeScript are migrated this way.

## U33. The architecture.md of a host

The host's `appsettings.json` is its run time configuration only: the compile time keys never pollute it. The choices
made at build time are described in a document generated next to it: `architecture.md`, the App described from its
content.

**Detect:**
- A `"ProjectCompileKeys"` at the root of a `ckonf.json` (a Builder's or an AppContext of the central one).
- A hand-written run time configuration of a host (an `appsettings.json` that is not generated, its user-secrets) with a
  `[Compile]` value of a model: NgApp's `RequestPath`, `DevServerPort`, the keys of "TypeScript"...
  (`"Local:PartyClient:App:NgApp:DevServerPort"`).
- In code: `PartyComponentInfo.CompileKeys`, `PartyComponentInfo.IsCompileKey`.

**Do:**
1. Remove `"ProjectCompileKeys"` (it is an unknown key now).
2. Remove the `[Compile]` values from the run time configuration of a host: they are the build's (`ckonf.json`), burnt
   in its generated code (U18). A test that starts a party without builder configures them (they are keys of the model).
3. Run the builders and **commit the generated `architecture.md`** of each host (next to its `appsettings.json`), like
   the projection: `ckli build --build-impacts commit` does it.
4. **A contributor of your own** (`IAppBuilderContributor`) describes what it handles:
   `AppConfiguration.AddArchitecture( title, markdown )` adds a section (a level 2 heading, its content at level 3 or
   below). `ConfigurationModelMarkdown.AppendTable( builder, description, model, writtenKeys, compileView )` (CK.ConfigurationModel)
   writes a model as a table (its `[Compile]` properties only with `compileView: true`), `*(default)*` on the keys that
   the configuration doesn't write. Never a secret value.

**Behavior:**
- **`appsettings.json` has the run time keys only:** the compile time keys are always removed (a feature whose keys are
  all compile time keys is written `true`). In a host, a `[Compile]` value of its run time configuration that differs
  from the burnt one is ignored with a warning (U18).
- **`architecture.md`** starts with `<!-- Generated from {Builder}/ckonf.json: do not edit. -->`, then: the projects
  (the App, the Builder), the type set of the App, its configurable types by package, the configurable real objects
  (their package, their type, their model), the party (its full name, its remotes, its tenant domains, its configured features:
  their package, their options, the `[Compile]` values of their model), each client (its type set, its features). It is written
  only when it changes. A secret shows its `$SECRET` name only (a written secret value or a nested model holding a secret
  is never written).
- **A deployed host publishes its `architecture.md`** next to its executable (and `CK.AppHost.Published.json`): the
  deployment's generated Builder writes it from the deployment's configuration, with "The deployment" (the deployment,
  its bases, its publication properties, the names of its secrets, its values per deployment, the instances of a fleet:
  the facts of its manifest), and CK.AppDeployment ends it with "The publication" (the version, the build: its commit
  and date, the packages that the deployment adds and the engines added to the Builder).
- The `CKSetup.xml` path (a builder without `ckonf.json`) is unchanged: no projection, no `architecture.md`.

**Check:** each host project has an `architecture.md` next to its `appsettings.json`, committed; no `appsettings.json`
has a `"RequestPath"` or a `"DevServerPort"`. CK-Sample-AspNetAuth, CK-Configurator, the samples of CK-Ng-Admin,
CK-Ng-User-UserProfile, CK-Ng-Zorro-Contrib and CK-Observable-Domain have them.

## U34. The host sections: `[assembly: ConfigurationAnchor]`

A root key of an App is known: a structural key (the App's: `Name`, `Types`, `ExcludedTypes`, `Assemblies`,
`DiscoverAssembliesFromPath`, `CompileOption`, `GenerateSourceFiles`, `AppProject`, `HostProject`, `Singletons` (the
sections of its singletons, `[ConfigurationSection]`: U19, U40), `InstanceCount`, `Instances`, `MaxInstanceCount`; its
party's: `FullName`, `DomainName`, `PartyName`, `EnvironmentName`, `Parties`, `Local`, `Defaults`, `StoreRootPath`,
`TrashBinRetention`, `StrictConfigurationMode`), or a **host section**: a section of the host's configuration that the code of a
package reads by hand, declared by the assembly that reads it with `[assembly: ConfigurationAnchor( "Name" )]`
(CK.AppBuilder.Abstractions, namespace `CK.Core`). It is new: nothing breaks, but the configurator warns on an undeclared
root key.

**Detect:** a root key of an App in a `ckonf.json` that is none of the above, read by hand on the host's configuration
(`configuration.GetSection( "Demo" )`, `builder.Configuration["Demo:..."]`); the configurator's warning "Unknown key
'Demo' of the App: no package of the catalog declares it (a section of the host is declared by
[assembly: ConfigurationAnchor])."

**Do:** declare the section in the assembly whose code reads it. From CK-Sample-AspNetAuth's
`Auth3/Auth3.Auth3.App/AssemblyInfo.cs` (its `DemoData` reads `configuration.GetSection( "Demo" )` when the host starts):

```csharp
// The section that DemoData reads when the host starts: a root key of the App.
[assembly: CK.Core.ConfigurationAnchor( "Demo" )]
```

Without more, the section is free JSON. `SchemaUri` names the JSON Schema that describes it (with its fragment when it
is a part of a document), and `[assembly: ConfigurationAnchor<TModel>( "Name" )]` describes it by the configuration
model (U29) that the code reads it with, never a second description of it. From CK-AspNet's `CK.AppHost/AssemblyInfo.cs`:

```csharp
using CK.Core;

// The sections of the host's configuration that every host reads: the logging of Microsoft.Extensions.Logging (described
// by the schemastore's definition) and the GrandOutput of CK.Monitoring (free JSON: its reader has no model).
[assembly: ConfigurationAnchor( "Logging", SchemaUri = "https://json.schemastore.org/appsettings.json#/definitions/logging" )]
[assembly: ConfigurationAnchor( "CK-Monitoring" )]
```

**Behavior:**
- The tools read the declarations from the packages of the host (whatever the type set of the App: the host project, the
  packages that a deployment adds). The configurator (CK-Configurator) gives a host section the role "HostSection"; any
  other unknown root key of an App is a warning. The build doesn't read them (a `"$LOCK"` on a host section still fails:
  U18).
- `"Logging"` and `"CK-Monitoring"` are declared by CK.AppHost (CK-AspNet).

**Check:** the configurator reports no "Unknown key '...' of the App" warning. CK-Sample-AspNetAuth (Auth3's `"Demo"`)
is migrated this way.

## U35. The "TypeScript" client feature

The TypeScript of a client (its generated "ck-gen" folder) is the **"TypeScript" client feature**:
`TypeScriptClientFeature` (CK.TypeScript, namespace `CK.TypeScript`), its model `TypeScriptClientConfiguration` (same
namespace), all `[Compile]` (U18): the build reads it, the run time gets it from the generated code. A TypeScript
framework is a client feature that requires it: `"NgApp"` (CK.TS.Angular) keeps the web build of the client, its model
`NgAppConfiguration` (`[Compile]` `RequestPath` and `DevServerPort`). `ClientInfo` and `ClientDirectory` are gone: the
features of the client carry what the build computed.

**Detect:**
- In a `ckonf.json` (or a test configuration): a client with `"NgApp"` and without `"TypeScript"`; a TypeScript key
  (`TargetProjectPath`, `DefaultTypeScriptVersion`, `IntegrationMode`, `InstallYarn`, `GitIgnoreCKGenFolder`,
  `AutoInstallJest`, `EnableTSProjectReferences`, `DefaultCulture`, `ActiveCultures`, `TypeFilterName`, `Barrels`,
  `Types`) outside a `"TypeScript"` section; a client `"Types"` that lists
  `"CK.TS.Angular.NgAppClientFeature, CK.TS.Angular"` without `"CK.TypeScript.TypeScriptClientFeature, CK.TypeScript"`.
- In code: `ClientInfo`, `ClientDirectory`, `ITypeScriptFramework.Info`, `NgAppClientFeature.Info`,
  `HostingClientFeature.Info`; a test map that adds `typeof( ClientDirectory )`; a test that declares the clients of a
  party with `TypeScriptBinPathAspectConfiguration` (`EnsureAspect<TypeScriptBinPathAspectConfiguration>()`).

**Do:**
1. **Every TypeScript client declares `"TypeScript"`**, with the TypeScript keys of the client; `"NgApp"` keeps
   `"RequestPath"`, `"DevServerPort"` and its options (`"DesktopNgApp"`, U31). From CK-TypeScript's
   `CK.TypeScript.Engine/README.md`:

   ```jsonc
   "MiniApp": { "Types": [ "CK.Ng.Cris.AspNet.CrisAspNetPackage, CK.Ng.Cris.AspNet" ],
                "TypeScript": { "ActiveCultures": [ "en", "fr" ] },
                "NgApp": { "DevServerPort": 4201 },
                "Hosting": true }
   ```

   Without TypeScript keys: `"TypeScript": true`. From CK-Configurator's `ckonf.json`:

   ```jsonc
   "PartyClient": {
     "App": {
       "TypeScript": true, "NgApp": { "RequestPath": "/", "DevServerPort": 4500 },
       "Hosting": true
     }
   }
   ```

   A client that lists its types also lists the "TypeScript" feature (a key doesn't bring its type in a restricted set,
   U1): `"CK.TypeScript.TypeScriptClientFeature, CK.TypeScript"`. The builders' generated `ckonf.json` and the
   deployments' `ckonf.merged.json` follow at the next build (commit them).
2. **The code that read a `ClientInfo`** reads the features of the client: its web build, `IWebAppBuild`
   (CK.AppIdentity.PartyClient: `ProjectPath`, `OutputPath`, `RequestPath`, `DevServerPort`, `GetDevServerStart`), its
   hosting, `HostingClientFeature` (`Name`, `RequestPath`, `DevServerPort`, `UseDist`, `StaticFiles`, `Build`), its
   TypeScript, `TypeScriptClientFeature` (`ProjectPath`, `TypeFilterName`, `Facts`, `Model`). The client applications
   that the publication of a host builds are in its `$StObjGen/Clients.props`, written by the TypeScript engine.
3. **A web build of your own** (an `IWebAppBuild`) implements `RequestPath` and `DevServerPort`. From CK.TS.Angular's
   `NgAppClientFeature`:

   ```csharp
   /// <inheritdoc />
   public string RequestPath => Model.RequestPath ?? NgAppConfiguration.GetDefaultRequestPath( Client.Name );

   /// <inheritdoc />
   public int DevServerPort => Model.DevServerPort ?? 0;
   ```

4. **A test that runs the engine without builder** lists `typeof( TypeScriptClientFeature )` and
   `typeof( TypeScriptClientFeatureDriver )` in its map (no `ClientDirectory`, no `TypeScriptBinPathAspectConfiguration`
   for the clients of a party) and configures what the build would burn. From CK-AppHost-Desktop's `DesktopNgAppTests`:

   ```csharp
   c[$"Local:PartyClient:{name}:TypeScript:ProjectPath"] = project.StartsWith( TestHelper.TestProjectFolder )
                                                               ? project.RemovePrefix( TestHelper.TestProjectFolder ).Path
                                                               : project.Path;
   c[$"Local:PartyClient:{name}:NgApp:RequestPath"] = name == "App" ? "/" : "/mini-app";
   c[$"Local:PartyClient:{name}:NgApp:DevServerPort"] = name == "App" ? "4200" : "4201";
   c[$"Local:PartyClient:{name}:Hosting"] = "true";
   ```

**Behavior:**
- **"TypeScript" is the build feature of a client:** the `TypeScriptAppBuilderContributor` (CK.TypeScript.Engine) makes
  each client that declares it a `TypeScriptBinPathAspectConfiguration` of its App (its `ConfigurationPath`: the path of
  its "TypeScript" section in the host's configuration); the contributor of CK.TS.Angular.Engine completes it from the
  model of "NgApp" (`RequestPath`, `DevServerPort`: the client is then a client application). A client that declares
  `"NgApp"` without `"TypeScript"` is a build error ("... add "TypeScript": true (or its section) to the client."), as a
  client with two build features. The request path of "NgApp" starts with a `/`, is `/{kebab-name}` by default and is
  unique among the clients of an App.
- **The engine writes two values:** the `ProjectPath` of the client (its target project, relative to the host's project
  when it is under it) and its `Facts` (the union of the `[PartyClientFact]` of its selected TypeScript packages), burnt
  in the generated code by an engine handler of CK.TypeScript.Engine (`[TypeScriptClients]` on
  `TypeScriptClientFeatureDriver`). Configuring them in a `ckonf.json` is a build error ("can't be configured: the
  engine computes it"). At run time, `TypeScriptClientFeature.ProjectPath` is `Clients/{Name}` when it is unknown,
  `TypeFilterName` is `TypeScript{Name}` by default, and the `Facts` are contributed to the description of the client.
- `ITypeScriptFramework` (CK.TypeScript) has no member: it is the `[IsSingle]` abstraction of the framework of a client.
  `NgAppClientFeature.ProjectPath` is the one of the "TypeScript" feature, its `OutputPath` is
  `dist/{project folder}/browser`.

**Check:** every TypeScript key is in a `"TypeScript"` section, every client with `"NgApp"` has `"TypeScript"`, no `ClientInfo`
nor `ClientDirectory` is left; the builders run and the `ck-gen` of the clients is unchanged. CK-Sample-AspNetAuth,
CK-Configurator, CK-TS-AspNet (`MapClientsTests`) and CK-AppHost-Desktop (`DesktopNgAppTests`) are migrated this way.

## U36. `[OptionalAlsoRegisterType<T>]`

`[OptionalAlsoRegisterType<T>]` (CK.Abstractions, CK-Abstractions, namespace `CK.Core`) is the optional form of
`[AlsoRegisterType<T>]`: "if I'm in, this type must also be in, but if it's not here I can live with that". It has the
same forms (1 to 8 generic parameters, on a class, an interface, a struct or an enum, several times). It is new: nothing
to migrate.

**Detect:** an `[AlsoRegisterType<T>]` whose target may be excluded from a type set, or must keep its own optionality.

**Do:** use `[OptionalAlsoRegisterType<T>]` (or `<T1, T2, ...>`).

**Behavior:**
- `[AlsoRegisterType<T>]`: an excluded target is an error; an unregistered target is registered as required, an optional
  one is no more optional.
- `[OptionalAlsoRegisterType<T>]`: an excluded target is simply not added (an information is logged); an unregistered
  target is registered with its own optionality and never promoted: an optional package stays optional until something
  requires it. The closure of the required packages doesn't follow it.
- The configurator shows these targets as relations of the type.

**Check:** the engine runs.

## U37. The Poco union types are gone

The union types of the Poco type system (a `[UnionType]` property whose value is one of the types of a nested
`UnionTypes` class) are removed: `UnionTypeAttribute` (CK.StObj.Model), `IUnionPocoType` and `PocoTypeKind.UnionType`
(CK.StObj.Runtime), their JSON support (named "T1|T2" on the wire) and their TypeScript (`TSUnionType`). They were never
used by a package of the stack.

**Detect:** `[UnionType]`, a nested `UnionTypes` class in a Poco interface, `IUnionPocoType`, `PocoTypeKind.UnionType`,
`PocoTypeVisitor.VisitUnion`, `PocoTypeNameMap.MakeUnionType`, `IPocoPropertyInfo.UnionTypeDefinition`, `TSUnionType`.

**Do:** model the property otherwise: a property of one type, an `object?` (any Poco compliant value, written with its
type on the wire), an abstract Poco (`IPoco` interfaces with a common base), or one property per type. A code that
handled the union types (a visitor, a name map, a code generator) drops that case.

**Behavior:** a `[UnionType]` property no longer compiles (the attribute is gone). A JSON document that carries a
"T1|T2" type name is no longer read.

**Check:** none of the names of Detect is left; the engine runs. CK-TypeScript (`FullTSTests`, `IWithDefaults`) is
migrated this way.

## U38. `IPocoDirectory` is gone: the Poco type system describes the families

The setup time `IPocoDirectory` (CK.StObj.Runtime: `IPocoFamilyInfo`, `IPocoInterfaceInfo`, `IPocoPropertyInfo`), a first
discovery of the Poco families that fed the type system, is removed: the `IPocoTypeSystem` describes the families
(`PocoTypeSystemBuilder` discovers them). The run time `PocoDirectory` (CK.StObj.Model: `Create<T>()`, `Find`) doesn't
change. This concerns the code generators only.

**Detect:** `IPocoDirectory`, `IPocoFamilyInfo`, `IPocoInterfaceInfo`, `IPocoPropertyInfo`, `GetPocoDirectory()`,
`IPrimaryPocoType.FamilyInfo`, `IPrimaryPocoField.Property`, `IPocoTypeSystem.PocoDirectory`, an `IPocoDirectory`
parameter of a code generator.

**Do:**
- The family of a Poco: `IPrimaryPocoType` (`SecondaryTypes`, `AbstractTypes`, `Fields`, and its new
  `ClosureInterface`, `IsClosedPoco`, `ExternallyImplementedProperties`); the families of an abstract Poco:
  `IAbstractPocoType.PrimaryPocoTypes` (instead of `OtherInterfaces`); a type: `IPocoTypeSystem.FindByType`.
- The declared properties of a field: `IPrimaryPocoField.DeclaredProperties` (instead of `Property.DeclaredProperties`).
- The stub classes of a family (for `FindOrCreateAutoImplementedClass`): `PocoStubs` (CK.StObj.Runtime), from
  `IDynamicAssembly.GetPocoStubs()` or the `ServiceContainer` of the run: `GetPocoClass( primary )`,
  `GetPocoFactoryClass( primary )`, `TryFind( pocoInterface, out primary, out pocoClass )`. From CK-Database's
  `SqlCallableAttributeImpl` (`.SourceGen.cs`, `.SqlCallContextInfo.cs`):

  ```csharp
  SqlParameterHandlerList sqlParamHandlers = new SqlParameterHandlerList( sqlObject, dynamicAssembly.GetPocoStubs() );
  ```

  ```csharp
  pocoMappedType = poco.TryFind( param.ParameterType, out _, out var pocoClass ) ? pocoClass : null;
  ```

**Behavior:** the checks of the Poco families keep their messages. A Poco type of a SQL procedure that is not a Poco of
the App is an error (it was a `NullReferenceException`).

**Check:** none of the names of Detect is left; the engine runs. CK-Cris, CK-Cris-TypeScript, CK-TypeScript and
CK-Database are migrated this way.

## U39. The Poco type system is built and locked before the code generation (CK.Poco.Engine, CK.Engine.Core)

The Poco type system leaves the legacy engine: it is the package **CK.Poco.Engine** (CK-Engine, the CK-Engine version
line), its contracts (`IPocoType`, `IPocoTypeSystem`, `IPocoTypeSystemBuilder`, the type sets, the visitors) included,
in the same namespace `CK.Setup`. It is a product of the engine handlers (CK.Engine.ReaDI): the builder of each App
is created by the collect, the handlers that take it register their types, then it is locked, **before** the legacy
code generation. The scopes of the engine run (`GenContext`, `AppGenContext`) and the burnt values
(`CompiledConfigurationBuilder`) are in the package **CK.Engine.Core** (CK-Engine), same namespace.
`[RegisterPocoType]` and `[ExternalName]` move to CK.Abstractions (same namespace `CK.Core`). The models and the
applications don't change.

**Detect:** a code generator that registers a type in the `IPocoTypeSystemBuilder` (`Register`, `RegisterOblivious`,
`SetNotSerializable`, `SetNotExchangeable`) during its `Implement`; a specialization of `RegisterPocoTypeAttribute`;
`CreateAutomaticServices( alterPocoTypeSystem: ... )`; a package reference to CK.StObj.Model only for
`[RegisterPocoType]` or `[ExternalName]`.

**Do:**
- A type to register: `[RegisterPocoType( typeof( T ) )]` on a type of the package (as before), or an engine handler
  that takes the builder of the App. From CK.Poco.Engine's `RegisterPocoTypeAttributeImpl`:

  ```csharp
  [ReaDI]
  public void Register( IActivityMonitor monitor, AppGenContext app, PocoTypeSystemBuilder builder )
  ```

- A specialization of `RegisterPocoTypeAttribute` calls `base( type )`: it reaches the same implementation (the
  attribute is not inherited by the subclasses of the decorated type: `Inherited = false`).
- `CreateAutomaticServices` has no `alterPocoTypeSystem`: register the types with the attribute.

**Behavior:**
- The type system is locked before the legacy code generation: a code generator that registers a type in its
  `Implement` fails (the builder is locked). `[WaitFor] IPocoTypeSystem` and `IPocoSerializationServiceEngine` are
  satisfied at the first pass.
- The support types of the Pocos (`ImplementPocoRequiredSupport`) are computed after every registration: a generated
  `G0.cs` may contain support types that were missing.

**Check:** the engine runs; no code generator registers a Poco type. CK-TypeScript (`RegisterTypeScriptTypeAttribute`)
is migrated this way.

## U40. The App aspects are gone: the singletons of an App, Globalization is one

An App configures its **singletons**: a type that declares its section with `[ConfigurationSection( "Name" )]`
(CK.AppBuilder.Abstractions, CK-Abstractions) is configured in the `"Singletons"` of the App in `ckonf.json`, at the
same path in the host's `appsettings.json` (`"Singletons:Name"`, U43). A singleton has no activation: it
applies in every App whose type set holds it, with its defaults without a section. The App aspects are removed:
`[AppAspect]`, `[AppAspectOption]`, `IAppAspect`, `IAppAspectOption<TAspect>` (CK.AppBuilder.Abstractions),
`IAppAspectApply` and `AppConfiguration.Aspects` (CK.Engine.Configuration, CK-ResourceSpace), the `"Aspects"` of an App.
The AppContext aspects are gone too (U45): the database is the "SqlServer" configurable real object (U44).

Globalization, the only App aspect, is the **"Globalization" singleton**: `GlobalizationConfiguration`, in the new
package **CK.Globalization.Abstractions** (CK-Globalization-Engine, its version line starts at 4.0.0), with
`ILocalePackageAttribute` and `[LocalePackage]`. CK.Globalization.StObj is retired (its tombstone fails the build of
its consumers with `CKDEPRECATED`). Its engine, CK.Globalization.Engine, is a handler of the engine run that reads the
configuration of the App: the engine run receives the configuration of the AppContext (`CKEngine.RunAsync( ...,
IConfiguration? appContextConfiguration )`) and a handler reads the Compile view of a singleton with
`AppGenContext.TryReadConfiguration`.

**Detect:**
- a package reference to `CK.Globalization.StObj`;
- a key of an App that is the section of a singleton (`"CrisExecutionHost"`, `"Globalization"`), an `"Aspects"` key in an
  App (or in the central `"Defaults:App"`), a `"$LOCK"` path that starts with such a key;
- `GlobalizationAspectConfiguration`, `GlobalizationBinPathAspectConfiguration`, `GlobalizationAppAspect`,
  `GlobalizationAppAspectConfiguration`, `GetActiveCultures()`;
- `[AppAspect]`, `[AppAspectOption]`, `IAppAspect`, `IAppAspectOption<`, `IAppAspectApply`, `AppConfiguration.Aspects`.

**Do:**
1. A package that carries back-end translations references **CK.Globalization.Abstractions** instead of
   CK.Globalization.StObj (from CK-UserManagement's CK.UserManagement). Before:

   ```xml
   <PackageReference Include="CK.Globalization.StObj" Version="3.0.0-0.uc.4.ci.113" />
   ```

   After: a `<PackageReference Include="CK.Globalization.Abstractions" ... />` in the version line of
   CK-Globalization-Engine, 4.0.0-0.uc (its first build is 4.0.0-0.uc.4.ci.1: the 3.0.0 line has no
   CK.Globalization.Abstractions). `[LocalePackage]` keeps its name and its namespace (`CK.Globalization`): the code doesn't change. Any attribute that
   implements `ILocalePackageAttribute` (an `IEmbeddedResourceTypeAttribute`) brings the server locales of the type it
   decorates, like `[LocalePackage]`.
2. Move the sections of the singletons under the `"Singletons"` of their App. The Globalization App aspect (from
   CK-Ng-Admin's sample). Before:

   ```jsonc
   "Aspects": { "Globalization": { "ActiveCultures": "fr" } },
   ```

   After:

   ```jsonc
   "Singletons": { "Globalization": { "ActiveCultures": "fr" } },
   ```

   A run property (U19, from CK-Sample-AspNetAuth's central `ckonf.json`). Before:

   ```jsonc
   "CrisExecutionHost": { "ParallelRunnerCount": 2 },
   ```

   After:

   ```jsonc
   "Singletons": { "CrisExecutionHost": { "ParallelRunnerCount": 2 } },
   ```

   A `"$LOCK"` names the path in the App: `"$LOCK": { "Singletons:CrisExecutionHost:ParallelRunnerCount": "Compile" }`.
   The host's `appsettings.json` has the same `"Singletons"`, and the code that reads a singleton's section at run time
   reads `"Singletons:Name"` (U43).
3. A test that configured Globalization with the engine configurations gives the configuration of its AppContext to the
   engine run (from CK-Ng-User-UserProfile's `UserPasswordLostTests`). Before:

   ```csharp
   configuration.EnsureAspect<CK.Setup.GlobalizationAspectConfiguration>();
   var globalization = configuration.FirstBinPath.EnsureAspect<CK.Setup.GlobalizationBinPathAspectConfiguration>();
   globalization.ActiveCultures = "fr";
   ```

   After:

   ```csharp
   var appContext = ImmutableConfigurationSection.CreateFromJson( "ckonf", """{ "App": { "Singletons": { "Globalization": { "ActiveCultures": "fr" } } } }""" );
   ...
   var engineRes = (await configuration.RunAsync( TestHelper.Monitor, appContextConfiguration: appContext )).ShouldNotBeNull();
   ```

   `CKEngine.RunAsync( this EngineConfiguration configuration, IActivityMonitor monitor, AssemblyCache.Result? assemblies = null, IConfiguration? appContextConfiguration = null )`
   (CK.Engine, CK-StObj): any `IConfiguration` whose `"App"` (or the item of `"Apps"` of the BinPath) is the App. A test
   that only needs the cultures of the locale files gives nothing: the singleton applies with its defaults. A test whose
   types are explicit adds `typeof( GlobalizationConfiguration )` to its
   types when no assembly of the test brings CK.Globalization.Abstractions.
4. An App aspect of its own becomes a singleton: a type with `[ConfigurationSection( "Name" )]` whose configuration is its
   model (the model parameter of its constructor, or the type itself when it is a model, an `IConfigurationModel`: U42),
   its engine side an engine attribute on it whose implementation reads its configuration. From
   CK.Globalization.Abstractions and CK.Globalization.Engine:

   ```csharp
   [ConfigurationSection( "Globalization" )]
   [GlobalizationEngine]
   public sealed class GlobalizationConfiguration : IConfigurationModel
   {
       [Compile]
       public IReadOnlyList<string> ActiveCultures { get; init; } = [];
   }
   ```

   ```csharp
   [ReaDI]
   public GlobalizationSpace? StartSpace( IActivityMonitor monitor, AppGenContext app )
   {
       if( !app.TryReadConfiguration<GlobalizationConfiguration>( monitor, DecoratedItem, out var configuration ) ) return null;
   ```

   `AppGenContext.TryReadConfiguration<TModel>( monitor, configurable, out model )` (CK.Engine.Core, CK-Engine) reads the
   Compile view of the model (only its `[Compile]` values) from `"Singletons:Name"`: false is an error (logged), true with
   a null model when the App doesn't contain the type. The App builder burns the `[Compile]` values of the model of a
   singleton (they are never projected in `appsettings.json`). An option of an App aspect has no equivalent: an option
   is a party feature's or a client feature's.

**Behavior:**
- Globalization applies in every App whose type set holds `GlobalizationConfiguration` (an App that references a package
  with `[LocalePackage]`): there is no activation any more. Without configured `ActiveCultures`, the cultures are the
  ones of the locale files of the packages (`Res/locales/{culture}.jsonc`): an App that didn't declare the aspect now
  merges its back-end translations, and a malformed locale file of its packages fails its build.
- A type decorated by an `ILocalePackageAttribute` that is not a resource group fails the build
  (`[LocalePackage] can only decorate an IResourceGroup or IResourcePackage: '...' implements neither.`).
- A singleton key in `"Singletons"` can't be `false` (an error); a root key of an App named like a singleton is no
  more its section: the configurator reports it (a warning: its section belongs under `"Singletons"`).
- An `"Aspects"` key in an App is a plain key of the host's configuration (projected as is): nothing reads it.
- A singleton that has `[Run]` properties is an App singleton (an `ISingletonAutoService` or a real object); a singleton
  that is its own model without run property (`GlobalizationConfiguration`) is not.

**Check:** no reference to CK.Globalization.StObj (a `CKDEPRECATED` error names it); no `"Aspects"` key in an App and
no section of a singleton at the root of an App in `ckonf.json` (the configurator warns); the hosts' `appsettings.json`
have the `"Singletons"` of their App (U43). CK-UserManagement, CK-Ng-User-UserProfile, CK-Ng-Admin and CK-Sample-AspNetAuth are migrated this way.

## U41. The engine run is never skipped; the legacy aspects are created in the run

The engine run could be skipped before it started: when a `BaseSHA1` was set (CKSetup), the `G0.cs` and the generated
assembly carried this signature, and no aspect required a run. This skip is removed: the engine always runs. Gone:
`EngineConfiguration.ForceRun` and its `<ForceRun>` element (CK.Engine.Configuration, CK-ResourceSpace),
`IStObjEngineAspect.OnSkippedRun` and `IStObjEngineConfigureContext.CanSkipRun` (CK.StObj.Runtime), `StObjEngine.RunSkipped`
(its `Initialize` has no `out bool canSkipRun` any more), `RunStatus.Skipped` (CK.Engine) and the `allowSkippedRun`
parameter of `EngineTestHelperExtensions.RunSuccessfullyAsync` (CK.Testing.Engine), all in CK-StObj.

The legacy aspects (the `EngineConfiguration.Aspects`) are created and configured in the engine run, by an action of
CK.Engine: the `LegacyEngineConfiguration` builder of the `GenContext` holds the engine configuration, and its closing
creates the aspects (the `LegacyAspects` product) before the legacy engine collects the types (`LegacyCollect`). An
action of the `GenContext` that takes the `LegacyEngineConfiguration` can add a legacy aspect configuration before.

**Detect:** `ForceRun` (C#, or a `<ForceRun>` element of a `CKSetup.xml`), `CanSkipRun`, `OnSkippedRun`, `RunSkipped`,
`RunStatus.Skipped`, `allowSkippedRun`, `RunSuccessfullyAsync( false )`.

**Do:**
1. Remove the `ForceRun` assignments: a run is never skipped (from CK-Globalization-Engine's `GlobalizationTestHelper`).
   Before:

   ```csharp
   // A new generated assembly per run (it is loaded by the test), and the run is never skipped.
   config.GeneratedAssemblyName = EngineConfiguration.GeneratedAssemblyNamePrefix + DateTime.UtcNow.ToString( ".yMMdHHmsfffff" );
   config.ForceRun = true;
   ```

   After:

   ```csharp
   // A new generated assembly per run (it is loaded by the test).
   config.GeneratedAssemblyName = EngineConfiguration.GeneratedAssemblyNamePrefix + DateTime.UtcNow.ToString( ".yMMdHHmsfffff" );
   ```

   A `<ForceRun>` element of a `CKSetup.xml` is ignored: remove it.
2. A legacy aspect of its own (an `IStObjEngineAspect`) removes its `OnSkippedRun` (from CK-Database's `SqlSetupAspect`).
   Before:

   ```csharp
   bool IStObjEngineAspect.OnSkippedRun( IActivityMonitor monitor )
   {
       return true;
   }
   ```

   After: nothing. An aspect that set `context.CanSkipRun` in its `Configure` removes it (CK-Database's `SetupableAspect`
   compared the signature of the database with the `BaseSHA1`: the database setup always runs).
3. A test that called `RunSuccessfullyAsync( false )` (`allowSkippedRun`) calls `RunSuccessfullyAsync()`: it throws when
   the run fails. A `RunStatus.Skipped` check is gone: a status is `Succeed` or `Failed`.
4. (New, optional) An engine handler that needs a legacy aspect adds its configuration in the `GenContext`, before the
   aspects are created (from CK-StObj's `EngineHandlersTests`):

   ```csharp
   [ReaDI]
   public void AddAspect( GenContext gen, LegacyEngineConfiguration configuration )
   {
       configuration.Configuration.AddAspect( new ContributedAspectConfiguration() );
   ```

   An action of an App (or of an inner scope) must not take the `LegacyEngineConfiguration`: its closing would wait for
   the Apps, after the collect.

**Behavior:**
- The engine always runs: the code is generated (and compiled when asked), the aspects run (the database setup), even
  when nothing changed. A run without `BaseSHA1` (the App builder, the tests) was never skipped: nothing changes there.
- The legacy aspects are created in the run: an aspect that can't be created or configured fails the action
  `CreateAspects` ("The legacy engine failed to create and configure its aspects."), the collect is not called and the
  run fails.
- With a `BaseSHA1`, the `G0.cs` and the generated assembly are written again even when they are up to date.

**Check:** none of the detected names is left; the builds and the tests pass. CK-ResourceSpace, CK-StObj, CK-Database,
CK-Sqlite, CK-TypeScript and CK-Globalization-Engine are migrated this way.

## U42. `IConfigurationModel` is the only marker of a configuration model

A configuration model (U29) is a concrete class that implements `IConfigurationModel` (CK.Abstractions, CK-Abstractions,
namespace `CK.Core`): `[ConfigurationModel]` (`ConfigurationModelAttribute`) is removed. `IConfigurationModel.Validate`
has a default implementation that does nothing: a model without validation implements the interface and nothing else.

- **The keys of a model include the properties inherited from its base classes** (they were the properties declared by
  the class only). A model that can be specialized declares `Validate` as `public virtual`, and an override calls the
  base one. The engines generate the setter of an inherited key on the class that declares it (`[UnsafeAccessor]`).
- **A model is its own model:** `ConfigurationOwner.TryGet` (CK.ConfigurationModel, CK-ConfigurationModel) gives the
  type itself as the model of a type that is a model (it gave no model): the code that handled this case by hand
  calls `TryGet` only.
- **A real object (`IRealObject`) is configurable only as its own model:** a real object that is not a model and has a
  model parameter in its public constructor, or its own decorated properties (`[Compile]`, `[Init]`, `[Run]`), is an
  error. The parameter of a `StObjConstruct` method no longer designates a model (`ConfigurationOwner.StObjConstructMethodName`
  is gone).

**Detect:** `[ConfigurationModel]`, `ConfigurationModelAttribute`, `ConfigurationOwner.StObjConstructMethodName`,
`ConfigurationOwner.IsModel` (a self model handled by hand), a model parameter of a `StObjConstruct` method.

**Do:**
1. Remove `[ConfigurationModel]` and implement `IConfigurationModel` (from CK-Globalization-Engine's
   CK.Globalization.Abstractions). Before:

   ```csharp
   [ConfigurationSection( "Globalization" )]
   [ConfigurationModel]
   [GlobalizationEngine]
   public sealed class GlobalizationConfiguration
   ```

   After:

   ```csharp
   [ConfigurationSection( "Globalization" )]
   [GlobalizationEngine]
   public sealed class GlobalizationConfiguration : IConfigurationModel
   ```

   A model that validates itself already implements it: it only loses its attribute (from CK-Database's
   CK.SqlServer.Setup.Model). Before:

   ```csharp
   [ConfigurationModel]
   public sealed class SqlServerConfiguration : IConfigurationModel
   ```

   After:

   ```csharp
   public sealed class SqlServerConfiguration : IConfigurationModel
   ```

2. Code that finds the model of a type calls `ConfigurationOwner.TryGet` only (from CK-AppBuilder's
   `SingletonCompileValues`). Before:

   ```csharp
   Type? modelType;
   if( ConfigurationOwner.IsModel( singleton ) )
   {
       modelType = singleton;
   }
   else if( !ConfigurationOwner.TryGet( singleton, out modelType, out _, out var ownerError ) )
   {
   ```

   After:

   ```csharp
   // A singleton that is a configuration model is its own model (ConfigurationOwner.TryGet).
   if( !ConfigurationOwner.TryGet( singleton, out var modelType, out _, out var ownerError ) )
   {
   ```

   A code that lists the configurable types and gives `TryGet` any type sees a plain model as its own model: it keeps it
   only when the model is configured as such (CK-Configurator's `TypeAnalyzer` keeps a model that is a
   `[ConfigurationSection]` singleton).
3. A specialized model (from CK-ConfigurationModel's tests):

   ```csharp
   public class BaseModel : IConfigurationModel
   {
       /// <summary>
       /// Gets the name.
       /// </summary>
       public string Name { get; init; } = "base";

       [Compile]
       public int Level { get; init; } = 1;

       public virtual void Validate( IConfigurationValidationContext context )
       {
           if( Name.Length == 0 ) context.Error( $"'{context.Path}:Name' is empty." );
       }
   }

   public sealed class DerivedModel : BaseModel
   {
       public int Extra { get; init; } = 2;

       public override void Validate( IConfigurationValidationContext context )
       {
           base.Validate( context );
           if( Extra < 0 ) context.Error( $"'{context.Path}:Extra' is negative." );
       }
   }
   ```

   The section of a `DerivedModel` has the keys `Name`, `Level` and `Extra`. A base class that declares a key must be
   public when an engine generates the model (an option, a feature, a client feature).
4. A real object configured by a model is the model: it implements `IConfigurationModel` (its settable properties are
   the keys of its section) instead of receiving a model.

**Behavior:**
- The section of a specialized model accepts the keys of its base classes (they were unknown keys), and its JSON Schema
  describes them.
- A property that hides an inherited one is an error of the model ("... has two properties 'X' (a property hides an
  inherited one): a key is declared once.").
- A real object that is not a model with a model parameter or its own configuration properties fails:
  "'X' is a real object that is not a configuration model and has ...: a real object is configurable only as its own
  model (an IConfigurationModel)."
- The error of a type that is not a model says "it must be a concrete class that implements IConfigurationModel".

**Check:** no `[ConfigurationModel]` is left; the builds and the tests pass. CK-Abstractions, CK-ResourceSpace,
CK-ConfigurationModel, CK-Engine, CK-StObj, CK-AppBuilder, CK-Globalization-Engine, CK-AppIdentity, CK-Cris,
CK-Metrics, CK-AspNet, CK-TypeScript, CK-Database, CK-AppIdentity-Transport, CK-AppHost-Desktop, CK-Mailer,
CK-TS-AspNet, CK-TS-Angular, CK-UserManagement, CK-Ng-User-UserProfile and CK-Configurator are migrated this way.

## U43. A singleton's section is `"Singletons:Name"` at run time too

The section of an App singleton (`[ConfigurationSection( "Name" )]`, U40) has one path: `"Singletons:Name"` in the App of
`ckonf.json` **and** in the host's `appsettings.json`. The App builder writes the `"Singletons"` of an App as is in the
host's `appsettings.json` (the sections were at its root): the run time reads `"Singletons:Name"`, a run property's
path is `"Singletons:Name:Property"`. `ConfigurationRunProperty.ConfigurationPath` (CK.Engine.Configuration,
CK-ResourceSpace) is removed: `ConfigurationRunProperty.Path` is the only path.

**Detect:**
- code that reads the section of a singleton by hand (`GetSection( "Name" )`, `configuration["Name:..."]` with the name
  of a `[ConfigurationSection]` of the App);
- a run property's path without `Singletons:` (`"CrisExecutionHost:ParallelRunnerCount"`): an `IConfigurePropertyCommand.PropertyPath`,
  a test configuration, a `BinPathConfiguration.LockedRunValues` entry;
- `ConfigurationRunProperty.ConfigurationPath`;
- a section of a singleton at the root of an App in `ckonf.json` (the run time no longer reads it).

**Do:**
1. A singleton that reads its section reads `"Singletons:Name"` (from CK-Configurator's `ConfiguratorCatalogService`).
   Before:

   ```csharp
   var section = configuration.GetSection( "Configurator" );
   ```

   After:

   ```csharp
   var section = configuration.GetSection( "Singletons:Configurator" );
   ```

   Its section is in the `"Singletons"` of its App (from CK-Configurator's central `ckonf.json`). Before:

   ```jsonc
   "Configurator": { "AnalyzerProject": "CK.Configurator.Catalog.Worker/CK.Configurator.Catalog.Worker.csproj" }
   ```

   After:

   ```jsonc
   "Singletons": { "Configurator": { "AnalyzerProject": "CK.Configurator.Catalog.Worker/CK.Configurator.Catalog.Worker.csproj" } }
   ```

2. A run property is named by its full path (from CK-Sample-AspNetAuth's `SampleTests`). Before:

   ```csharp
   const string path = "CrisExecutionHost:ParallelRunnerCount";
   ```

   After:

   ```csharp
   const string path = "Singletons:CrisExecutionHost:ParallelRunnerCount";
   ```

   The same in a test configuration (from CK-Cris's `DynamicConfigurationTests`):
   `configuration.FirstBinPath.LockedRunValues.Add( "Singletons:Fake:Options:Delay" );`,
   `Configuration( ("Singletons:Fake:RunnerCount", "3") )`.
3. Code that used `ConfigurationRunProperty.ConfigurationPath` uses `Path` (from CK-AppBuilder's `AppBuilderLocks`).
   Before:

   ```csharp
   foreach( var p in runProperties ) a.DeclareRunValue( p.ConfigurationPath );
   ```

   After:

   ```csharp
   foreach( var p in runProperties ) a.DeclareRunValue( p.Path );
   ```

4. Run the builders and commit the hosts' `appsettings.json` (from CK-Sample-AspNetAuth's
   `Auth3.Auth3.Host`). Before:

   ```json
   "CrisExecutionHost": {
     "ParallelRunnerCount": 2
   }
   ```

   After:

   ```json
   "Singletons": {
     "CrisExecutionHost": {
       "ParallelRunnerCount": 2
     }
   },
   ```

**Behavior:**
- The values burnt by the build for a singleton (its `[Compile]` values, a `"$LOCK"` at `Compile`) are keyed
  `"Singletons:Name:..."` in `CompiledConfiguration.Values`.
- A root key of an App named like a singleton is a host section (U34), distinct from the singleton's section: the
  configurator warns that a singleton's section belongs under `"Singletons"`. `"Singletons"` must be an object (a build
  error otherwise).
- A change recorded by the dynamic configuration under the former path (`"CrisExecutionHost:ParallelRunnerCount"` in
  the store of the party) is dropped at start with a warning ("The recorded value of '...' is dropped: it is not a run
  property of the application anymore."): the configured value applies.

**Check:** no reader of a singleton's section without `Singletons:`, no `ConfigurationPath` of a run property; the
hosts' `appsettings.json` have the `"Singletons"` of their App. CK-ResourceSpace, CK-AppBuilder, CK-Cris,
CK-Configurator and CK-Sample-AspNetAuth are migrated this way.

## U44. The configurable real objects: `[ConfigurableRealObject]`, the `"RealObjects"` of an AppContext

A real object that models what the Apps of an AppContext share (a database server) is a **configurable real object**:
a real object that is its own configuration model (`IRealObject` and `IConfigurationModel`, U42) and names its section
with `[ConfigurableRealObject( "Name" )]` (`ConfigurableRealObjectAttribute`, CK.Abstractions, CK-Abstractions, namespace
`CK.Core`). It is configured by the AppContext: its section is the key `"Name"` of the `"RealObjects"` at the root of the
AppContext in `ckonf.json` (next to `"App"` or `"Apps"`; the entry of the AppContext in a central configuration), and the
same path, `"RealObjects:Name"`, in the `appsettings.json` of each host whose App contains it. At run time, the real
object gets its values from the host's configuration before any real object configures its services (its **start
values**). `IConfigurationSectionAttribute` (CK.Abstractions) names a section that has no activation:
`[ConfigurationSection]` (a singleton of an App, U40) and `[ConfigurableRealObject]` implement it.

**Detect:** a real object that reads its settings from the host's configuration by hand (a `ConfigureServices` that
takes an `IConfiguration` and reads a section); an AppContext aspect of your own (U45).

**Do:**
1. **Declare it** on a public class, a real object that is a configuration model: its keys are its settable properties
   (inherited ones included), their defaults their initializers. From CK-Database's CK.SqlServer.Setup.Model:

   ```csharp
   [ConfigurableRealObject( "SqlServer" )]
   [SqlServerEngine]
   public class SqlServerConfiguration : IRealObject, IConfigurationModel
   {
       [ConfigurationSecret]
       public ConfigurationSecretValue? DefaultDatabaseConnectionString { get; init; }

       public IReadOnlyDictionary<string, SqlServerDatabaseConfiguration> Databases { get; init; } = new Dictionary<string, SqlServerDatabaseConfiguration>();

       public bool GlobalResolution { get; init; }

       public bool IgnoreMissingDependencyIsError { get; init; }

       public virtual void Validate( IConfigurationValidationContext context )
       {
   ```

   A specialization keeps the name of its base (the attribute is inherited): it doesn't declare it again, it adds its
   keys and overrides `Validate` (U42).
2. **Configure it** in the `"RealObjects"` of the AppContext (from CK-Sample-AspNetAuth's central `ckonf.json`):

   ```jsonc
   "RealObjects": {
     "SqlServer": {
       "DefaultDatabaseConnectionString": "Server=.;Database=CKSampleAuth3;Integrated Security=True;TrustServerCertificate=true",
       "$LOCK": { "DefaultDatabaseConnectionString": "Compile" },
       // Each deployment has its database.
       "$PER_DEPLOYMENT": [ "DefaultDatabaseConnectionString" ]
     }
   },
   ```

   `true` (or no key) gives its defaults. A `"$LOCK"` and a `"$PER_DEPLOYMENT"` in the section are relative to it.
3. **A real object that needs its values takes it** in its `ConfigureServices`: the values are set when the services
   are configured, before any `ConfigureServices` is called (a `StObjConstruct` sees the initializers: the host's
   configuration doesn't exist yet). From CK.SqlServer.Setup.Model's `SqlDefaultDatabase`. Before:

   ```csharp
   void ConfigureServices( StObjContextRoot.ServiceRegister r, SqlDefaultDatabase defaultDatabase, IConfiguration? configuration = null )
   {
       var cs = configuration?["SqlServer:DefaultDatabaseConnectionString"];
       if( cs != null )
       {
           defaultDatabase.ConnectionString = cs;
       }
   }
   ```

   After:

   ```csharp
   void ConfigureServices( StObjContextRoot.ServiceRegister r, SqlServerConfiguration configuration )
   {
       if( configuration.DefaultDatabaseConnectionString?.Value is string cs )
       {
           ConnectionString = cs;
       }
   }
   ```

4. **Its engine side**, if any, is an engine attribute on it (`[SqlServerEngine]` above) whose implementation reads its
   model from the `GenContext`: `GenContext.TryReadConfiguration<TModel>( monitor, configurable, out model )`
   (CK.Engine.Core, CK-Engine) gives the Compile view (only its `[Compile]` values: the source of the generated code),
   `GenContext.TryReadBuildConfiguration` the whole model for an action at build time (U46). False is an error (logged);
   true with a null model when no App contains it.

**Behavior:**
- **No activation:** it applies in every App whose type set holds it, with its defaults without a section;
  `"Name": false` is an error. A key of `"RealObjects"` that no App holds is an error ("no App of the AppContext holds the
  configurable real object '...' (a missing package reference?)"); `"RealObjects"` must be an object; `"RealObjects"` in
  an App is an error (the AppContext configures them for all its Apps).
- **The rules** (`ConfigurableRealObjects.TryCollect`, CK.Engine.Configuration: the App builder, the engine and the
  configurator share them): the decorated class is an `IRealObject` and an `IConfigurationModel`; its name is a key (not
  empty, without `:`) unique in the AppContext; a specialization that declares the attribute again is an error; the model
  of the section is the most specialized type, the only leaf class derived from the decorated one (two leaves are an
  error: the specializations of the Apps of an AppContext are on one chain); it must be concrete (an abstract one is an
  error, for now).
- **The build reads and validates the section** with the most specialized type of the whole AppContext (an invalid value,
  an unknown key: the build fails). Each App receives the keys of its own most specialized type (an App without the real
  object receives nothing): its `[Compile]` values are burnt, a `"$LOCK"` in the section restricts its values in each App
  that receives it (a `"$LOCK"` on a real object that no App holds is an error), its `[ConfigurationSecret]` properties are
  declared (a plain value is reported: U20). The other values are written at `"RealObjects:Name"` in the host's
  `appsettings.json` (a section whose values are all burnt is written empty: `"SqlServer": {}` in Auth3's host); its `architecture.md` describes it ("The real objects": its package, its type, its keys).
- **The start values are generated:** the generated code reads `"RealObjects:Name"` in the `IConfiguration` of the
  startup services (the host's), sets the properties of the instance (a key that the configuration doesn't write keeps
  its initializer) and validates the model, first in `RealObjectConfigureServices`: no reflection at run time. An invalid
  value fails the configuration of the services (`AddStObjMap`). Without an `IConfiguration` in the startup services (a
  test without host), the initializers stay.
- `AppGenContext.TryReadConfiguration` refuses a configurable real object (it is read from the `GenContext`);
  `GenContext.TryGetRealObjects( monitor, out realObjects )` gives the configurable real objects of the run.

**Check:** the build succeeds; the hosts' `appsettings.json` have the `"RealObjects"` section (unless all its values are
burnt) and their `architecture.md` "The real objects". CK-Database (`SqlServerConfiguration`) and CK-Sample-AspNetAuth
(Auth3's database: `SampleTests`) are migrated this way.

## U45. The AppContext aspects are gone: the database is the "SqlServer" real object

The AppContext aspects are removed: what an AppContext configures is its configurable real objects (U44). Gone:
`[AppContextAspect]`, `[AppContextAspectOption]`, `IAppContextAspect`, `IAppContextAspectOption<TAspect>`
(CK.AppBuilder.Abstractions, CK-Abstractions); `IAppContextAspectApply`, `AppAspects`, `AppBuilderContext.Aspects`,
`AppBuilderContext.TryResolveSecret`, `AppConfiguration.ProjectValue( path, value, origin )` and
`AppConfiguration.ProjectedValueOrigins` (CK.Engine.Configuration, CK-ResourceSpace: `ProjectValue( path, value )`
stays); `AppContextAspects` (CK.AppBuilder, CK-AppBuilder); `SqlServerAspect` (CK.SqlServer.Setup.Model, CK-Database).
`"Aspects"` at the root of a `ckonf.json` (or of an AppContext of the central one) is an unknown key: an error. The
configurator has no AppContext aspect kind any more.

The database is the **"SqlServer" configurable real object**: `SqlServerConfiguration` (same keys) is a real object
with `[ConfigurableRealObject( "SqlServer" )]`, configured in the `"RealObjects"` of the AppContext, at
`"RealObjects:SqlServer"` in the hosts (it was the root section `"SqlServer"`); `SqlDefaultDatabase` takes its run time
connection string from it (U44).

**Detect:**
- `"Aspects"` at the root of a Builder's `ckonf.json`, of an AppContext of a central `ckonf.json` or of a deployment
  overlay (`Deployment/#X/ckonf.json`);
- a reader of `"SqlServer:DefaultDatabaseConnectionString"` in the host's configuration (a test, a configuration source,
  an environment variable `SqlServer__DefaultDatabaseConnectionString`);
- the removed names above.

**Do:**
1. Rename `"Aspects"` to `"RealObjects"` (from CK-Ng-Admin's sample). Before:

   ```jsonc
   "Aspects": {
     "SqlServer": { "DefaultDatabaseConnectionString": "Server=.;Database=AdminSampleDB_LOCAL;Integrated Security=True;TrustServerCertificate=true" }
   },
   ```

   After:

   ```jsonc
   "RealObjects": {
     "SqlServer": { "DefaultDatabaseConnectionString": "Server=.;Database=AdminSampleDB_LOCAL;Integrated Security=True;TrustServerCertificate=true" }
   },
   ```

   The same in a deployment overlay (from CK-Sample-AspNetAuth's `Deployment/#Production/ckonf.json`). Before:

   ```jsonc
   "Aspects": { "SqlServer": { "DefaultDatabaseConnectionString": { "$SECRET": "Auth3:Database" }, "$LOCK": null } },
   ```

   After:

   ```jsonc
   "RealObjects": { "SqlServer": { "DefaultDatabaseConnectionString": { "$SECRET": "Auth3:Database" }, "$LOCK": null } },
   ```

   The content of the section, its `"$LOCK"` and its `"$PER_DEPLOYMENT"` don't change.
2. A reader of the host's connection string reads `"RealObjects:SqlServer:DefaultDatabaseConnectionString"` (from
   CK-Sample-AspNetAuth's `SampleTests`). Before:

   ```csharp
   var connectionString = "SqlServer:DefaultDatabaseConnectionString";
   ```

   After:

   ```csharp
   var connectionString = "RealObjects:SqlServer:DefaultDatabaseConnectionString";
   ```

   An environment variable is `RealObjects__SqlServer__DefaultDatabaseConnectionString`. Code of the App takes
   `SqlDefaultDatabase` (or `SqlServerConfiguration`) rather than reading the configuration.
3. Run the builders and commit the hosts' `appsettings.json` and `architecture.md` (`ckli build --build-impacts commit`),
   from CK-Ng-Admin's sample host. Before:

   ```json
   "SqlServer": {
     "DefaultDatabaseConnectionString": "Server=.;Database=AdminSampleDB_LOCAL;Integrated Security=True;TrustServerCertificate=true"
   }
   ```

   After:

   ```json
   "RealObjects": {
     "SqlServer": {
       "DefaultDatabaseConnectionString": "Server=.;Database=AdminSampleDB_LOCAL;Integrated Security=True;TrustServerCertificate=true"
     }
   }
   ```

   In `architecture.md`, "The aspects" (``### AppContext aspect `SqlServer` ``) becomes "The real objects"
   (``### Real object `SqlServer` ``, with its type).
4. An AppContext aspect of your own becomes a configurable real object (U44), its `Apply` the action of an engine
   attribute on it (U46): a value that it projected (`ProjectValue( path, value, origin )`) is the section of the real
   object, written as is at `"RealObjects:Name"` (a `"$LOCK"` in it burns it); a secret that it resolved
   (`TryResolveSecret`) is resolved by `GenContext.TryReadBuildConfiguration`. From CK-Database. Before
   (`SqlServerAspect`):

   ```csharp
   [AppContextAspect( "SqlServer", TypeActivation.ByDefault )]
   public sealed class SqlServerAspect : IAppContextAspectApply
   {
       public SqlServerAspect( SqlServerConfiguration configuration, IConfiguration? section )
       ...
       public bool Apply( IActivityMonitor monitor, AppBuilderContext context, IReadOnlyList<AppConfiguration> apps )
       {
           ...
           context.EngineConfiguration.EnsureAspect<SetupableAspectConfiguration>();
           var sql = context.EngineConfiguration.EnsureAspect<SqlSetupAspectConfiguration>();
   ```

   After: `SqlServerConfiguration` is the real object (U44) and its engine attribute (`[SqlServerEngine]`,
   CK.SqlServer.Setup.Model) binds it to `SqlServerEngineAttributeImpl` (CK.SqlServer.Setup.Engine), see U46.

**Behavior:**
- "SqlServer" applies in every App that references CK.SqlServer.Setup.Model, as before; `"SqlServer": false` (which
  disabled the aspect) is an error. Without `DefaultDatabaseConnectionString` the build fails ("The "SqlServer" real
  object has no "DefaultDatabaseConnectionString" (in the "RealObjects" of the AppContext): the database can't be set
  up."); the build of a deployment can't set up the database (an error, as before).
- The section is checked with the model of the real object: an unknown key, an invalid value fail the build.
- `SqlDefaultDatabase` no longer reads `IConfiguration`: its connection string is the `DefaultDatabaseConnectionString`
  of the start values of `SqlServerConfiguration` (a burnt one included); without it (a test without host) it keeps
  the connection string of the setup.

**Check:** no `"Aspects"` key at the root of a `ckonf.json` (nor of an AppContext, nor of a deployment), none of the
removed names; no root `"SqlServer"` in a host's `appsettings.json`. CK-Database, CK-AppBuilder, CK-Configurator, the
samples of CK-Ng-Admin, CK-Ng-User-UserProfile and CK-Ng-Zorro-Contrib, CK-Sample-AspNetAuth and CK-Sample-MultiBinPath
are migrated this way.

## U46. `GenContext.TryReadBuildConfiguration`: the whole model of a real object at build time

An engine that acts on the external world at build time (the setup of a database) reads the **whole model** of its
configurable real object (U44), with the values of the build: `GenContext.TryReadBuildConfiguration<TModel>( monitor,
configurable, out model )` (CK.Engine.Core, CK-Engine). It is never a source of generated code (that is
`TryReadConfiguration`, the Compile view). The model is validated and its secrets are resolved by the reading:
- a burnt value (a `[Compile]` secret, or a value locked to `Compile` by a `"$LOCK"`) is the one that the builder burnt
  (already resolved: `#Dev/Secrets.json`, or the `CK_SECRETS_DIRECTORY` of the build of a deployment, U20);
- a secret that is not burnt comes from the development secrets in a development build; in the build of a deployment it
  is an error (its value belongs to the deployed host). A missing optional secret (`"$SECRET?"`) leaves its value
  absent; a name with the placeholders of a fleet is an error.

`GenContext.IsDeploymentBuild` says whether the run is the build of a deployment. The engine run receives them:
`CKEngine.RunAsync( this EngineConfiguration configuration, IActivityMonitor monitor, AssemblyCache.Result? assemblies =
null, IConfiguration? appContextConfiguration = null, IReadOnlyDictionary<string, string>? developmentSecrets = null, bool
isDeploymentBuild = false )` (CK.Engine, CK-StObj), and the `GenContext` constructor (same new parameters). The App
builder gives them (`#Dev/Secrets.json`, its deployment). It is new: nothing to migrate, but it replaces
`AppBuilderContext.TryResolveSecret` (U45).

**Detect:** an AppContext aspect that needed a secret at build time (`TryResolveSecret`); a test of an engine that
configures a real object with a secret.

**Do:**
1. The engine attribute of the real object reads the whole model in an action of the `GenContext` (from CK-Database's
   `SqlServerEngineAttributeImpl`):

   ```csharp
   [ReaDI]
   public void ConfigureSetup( IActivityMonitor monitor, GenContext gen, LegacyEngineConfiguration legacy )
   {
       // The setup of the database is done by the build (the legacy SQL layer can't generate the scripts): the build of a
       // deployment can't do it (its database is not the one of the build machine, and a build never changes it).
       if( gen.IsDeploymentBuild )
       {
           monitor.Error( "The database can't be set up by the build of a deployment: the \"SqlServer\" real object sets up the database at build time (the SQL layer can't generate the scripts yet). Leave this AppContext out of the deployment (\"Deployment\": { \"AppContexts\": [...] })." );
           return;
       }
       if( !gen.TryReadBuildConfiguration<SqlServerConfiguration>( monitor, DecoratedItem, out var configuration ) ) return;
       configuration ??= new SqlServerConfiguration();
       var engine = legacy.Configuration;
       engine.EnsureAspect<SetupableAspectConfiguration>();
       var sql = engine.EnsureAspect<SqlSetupAspectConfiguration>();
       if( configuration.DefaultDatabaseConnectionString?.Value is string defaultConnectionString )
       {
           sql.DefaultDatabaseConnectionString = defaultConnectionString;
       }
   ```

   Its engine attribute (CK.SqlServer.Setup.Model) names the implementation:

   ```csharp
   public sealed class SqlServerEngineAttribute : EngineAttribute
   {
       public SqlServerEngineAttribute()
           : base( "CK.Setup.SqlServerEngineAttributeImpl, CK.SqlServer.Setup.Engine" )
       {
       }
   }
   ```

   The action takes the `LegacyEngineConfiguration` to add a legacy aspect before the legacy engine creates them (U41).
2. A test gives the configuration of the AppContext and the development secrets to the run (from CK-Database's
   `SqlServerConfigurationTests`):

   ```csharp
   var secrets = new Dictionary<string, string> { { "Test:Db", TestHelper.GetConnectionString() } };
   var r = await configuration.RunAsync( TestHelper.Monitor,
                                         appContextConfiguration: Ckonf( """{ "SqlServer": { "DefaultDatabaseConnectionString": { "$SECRET": "Test:Db" }, "IgnoreMissingDependencyIsError": true } }""" ),
                                         developmentSecrets: secrets );
   ```

   (`Ckonf` wraps its argument: `{ "RealObjects": ..., "App": {} }`.) `isDeploymentBuild: true` runs it as the build of a
   deployment.

**Behavior:**
- A secret that the reading can't resolve fails the reading (false, the error logged): "... is the secret '...' that the
  build needs: its value is missing from "#Dev/Secrets.json" ...", or "... the build of a deployment never reads a secret
  (its value is given to the deployed host) unless it is burnt (a "$LOCK" to Compile).".
- The values of the model are the ones of the whole AppContext (the most specialized type of its Apps, U44), not the
  Compile view.

**Check:** the build of the development sets up the database with the secrets of `#Dev/Secrets.json`; a test of the
engine passes its secrets. CK-Database (`SqlServerEngineAttributeImpl`) uses it.

## U47. `TypeActivation` is gone: a configurable type is opt-in, or opt-out with `OptOut = true`

A party feature, an option of a party feature and an option of a client feature are opt-in (a party, a feature or a
client has them only when it declares them: `true` or their section) or opt-out (there unless the configuration turns
them off: `false`): one boolean, `OptOut`, replaces the `TypeActivation` enum of CK.Abstractions (`Optional`,
`ByDefault`, `Required`). A client feature is always opt-in. The singletons (`[ConfigurationSection]`, U40) and the
configurable real objects (`[ConfigurableRealObject]`, U44) have no activation.

**Detect:** `TypeActivation` (the declarations `[PartyFeature( "X", TypeActivation.Y )]`, `[PartyFeatureOption]`,
`[PartyClientFeature]`, `[PartyClientFeatureOption]`); a read of `Activation` on an `IConfigurableTypeAttribute`, a
`PartyComponentInfo`, a `PartyComponentOptionInfo`, an `ApplicationIdentityFeatureDriver` or a `ConfigurableOptionModel`;
`PartyComponentOptionInfo.IsRequired`; `ConfigurableTypePresence.TryGetPresence`; an attribute of your own that implements
`IConfigurableTypeAttribute`; a test that expects "is required: it can't be false." or "is required: it can't be turned
off".

**Do:**

1. **The declarations:** `TypeActivation.Optional` is removed (opt-in is the default), `TypeActivation.ByDefault` becomes
   `OptOut = true` (a named argument of `[PartyFeature]`, `[PartyFeatureOption]` and `[PartyClientFeatureOption]`), a
   `TypeActivation.Required` component becomes opt-out or opt-in (no component is always there). From
   CK.AppIdentity.KeyManagement, CK.AppIdentity.HttpEndpoint and CK.TS.AspNet.Clients:

   ```csharp
   [PartyFeature( "KeyManagement", OptOut = true )]
   public partial class KeyManagementFeatureDriver : ApplicationIdentityFeatureDriver<KeyManagementConfiguration>
   ```

   ```csharp
   [PartyFeature( "HttpEndpoint" )]
   ```

   ```csharp
   [PartyClientFeatureOption( "StaticFiles", OptOut = true )]
   ```

   A client feature has no boolean: `[PartyClientFeature( "NgApp" )]`. The opt-out features of the stack are
   "KeyManagement", "Transport", "CrisChannel", "PartyClient", "DevRunningStatus", "ObjectMixer" and "MailSender"; its
   opt-out options are "CngKeyStore" and "StaticFiles" (their "on" is the safe state); the other ones are opt-in (U48).
2. **A reader of the activation** reads `OptOut`: `IConfigurableTypeAttribute.OptOut` (a default interface member: false,
   opt-in; `IsOptional` is `!OptOut`), `PartyComponentInfo.OptOut` (`IsOptional` stays), `PartyComponentOptionInfo.OptOut`
   (`IsEnabledByDefault` is `OptOut`; `IsRequired` is gone), `ApplicationIdentityFeatureDriver.OptOut`,
   `ConfigurableOptionModel.OptOut`. The constructors of `PartyComponentInfo` and `PartyComponentOptionInfo` (the
   generated code) take a `bool optOut` instead of the activation.
3. **An attribute of your own** that implements `IConfigurableTypeAttribute` drops its `Activation`; when its types can
   be opt-out, it exposes `public bool OptOut { get; init; }` (otherwise the interface's default makes them opt-in).
4. **The presence rules** (`ConfigurableTypePresence`, CK.Engine.Configuration): `TryGetPresence( monitor, key,
   activation, kind, name, out isPresent )` is gone: `ConfigurableTypePresence.IsPresent( key, optOut )` for a
   configurable type, `ConfigurableTypePresence.CheckWithoutActivation( monitor, key, kind, name )` for a singleton or a
   real object.

**Behavior:**
- `false` turns an opt-out type off; `true` on an opt-out type and `false` on an opt-in one are redundant (a warning at
  start). No component can't be turned off: the error "is required: it can't be turned off" no longer exists.
- A singleton or a configurable real object set to `false` is an error: "The singleton 'X' can't be false.", "The real
  object 'X' can't be false.".
- The two sides of an asymmetric feature agree on `OptOut`.
- The configurator (CK-Configurator) shows opt-in or opt-out (its catalog: `ConfigurableType.OptOut`,
  `IConfigurableTypeInfo.OptOut`); `false` on an opt-in type of a local party or a client is a warning there too. It
  checks a configurable real object with the type that declares it: a key that only a specialization of the catalog has
  is a warning that names it and its package (valid only if the AppContext holds it).

**Check:** no `TypeActivation` is left; the engine runs and the parties start. Every repository of the stack is migrated
this way.

## U48. The options of the AuthCenter are opt-in

The login methods of the AuthCenter ("Password", "Passkey", "Oidc", "Weak"), "PasswordLost" and "UserInvitation" were
enabled as soon as their package was in the App; they are opt-in (U47): the configuration of the AuthCenter lists the
ones it uses. A package brought by a closure no longer turns a login method on.

**Detect:** an AuthCenter (`"Local": { "AuthCenter": ... }` in a `ckonf.json`, `c["Local:AuthCenter"] = "true"` in a
test) in an App that holds CK.AppIdentity.AuthCenter.Password, .Passkey, .Oidc or .Weak, CK.UserProfile.UserPassword.Lost
or CK.UserManagement.UserInvitation, and whose section doesn't list them.

**Do:** the section of the AuthCenter lists each option that it uses, `true` or its section. From the central
`ckonf.json` of CK-Sample-AspNetAuth:

```jsonc
"Local": {
  "AuthCenter": {
    "SessionLifetime": "1.00:00:00",
    // The options of the AuthCenter are opt-in: the login methods, the lost password flow and the invitations.
    "Password": true,
    "Weak": true,
    "PasswordLost": true,
    "UserInvitation": true,
    "Oidc": {
      "Schemes": { ... }
    },
    "Passkey": { ... }
  },
```

In a test (from CK-Ng-Admin's `UserManagementNgTests`):

```csharp
c["FullName"] = "UMTest/$Server";
// The options of the AuthCenter are opt-in.
c["Local:AuthCenter:Password"] = "true";
c["Local:AuthCenter:Weak"] = "true";
c["Local:AuthCenter:UserInvitation"] = "true";
```

`AuthCenterApplicationTestingExtensions.DefaultIdentity` (CK.Testing.Engine.AppIdentity.AuthCenter) declares "Password"
and "Weak", the two families of its `AuthCenterApplicationAssemblies`. List only the options whose package is in the App:
a key of an option that is not installed is an unknown key of the AuthCenter (an error). A `"Password": false` (or
another one) that turned a login method off is removed (redundant: a warning).

**Behavior:**
- An AuthCenter that doesn't list "Password" has no "Basic" login: the scheme listing doesn't show it, its login fails
  with `"Authentication.UnknownScheme"` (the same for "Weak", "Passkey" and "Oidc").
- "PasswordLost" without "Password" (or without the "MailSender" feature of the party) is an error once declared; it was
  disabled silently when it was there by default.
- "CngKeyStore" (the keys of a party in the TPM) and "StaticFiles" (the cache and security headers of a client
  application) stay opt-out.

**Check:** the scheme listing of the AuthCenter shows the same schemes as before; the lost password and the invitations
work. CK-Sample-AspNetAuth, CK-Ng-Admin, CK-Ng-User-UserProfile and CK-Ng-Zorro-Contrib are migrated this way.

## The final checklist

1. Every builder has a `ckonf.json` (its `"App"` or `"Apps"` with the keys of their party directly in them, the client
   applications declared with their features `"TypeScript"` (with its TypeScript keys), `"NgApp"` (with its request path
   and its dev server port) and `"Hosting"`, the `"RealObjects"`), its `CKSetup.xml` has no `<BinPaths>` (or is gone), and
   the hosts' `appsettings.json` start with the "Generated" line, committed (U1).
2. Every `Local:HttpEndpoint` has its `Urls` (or `Kestrel`) directly, `AddHttpEndpoint` is replaced by
   `ConfigureHttpEndpoint` and `Endpoints` by `Endpoint` (U2).
3. No `IPartyClientFactory`, `TypeScriptClient` nor `PartyClient` subclass is left: the clients are bags of client
   features, declared with `TypeScript`, `NgApp` and `Hosting` (U1, U3).
4. No `AllowFeatures` nor `DisallowFeatures` is left: the features are declared by their key (U4).
5. Every concrete feature driver calls `base( s )` and declares its feature with `[PartyFeature( "Name" )]` (or
   `OptOut = true`), every concrete client feature with `[PartyClientFeature( "Name" )]`; every party component abstraction declares `[IsSingle]` or `[IsMultiple]`; the engine maps of the tests
   list the generated directories, the tests without engine use CK.Testing.AppIdentity (U5).
6. No `PartyDescriptionFeatureDriver` nor `"PartyDescription"` key is left (U6).
7. Every key of a party is one of its own keys or a feature: the settings are in the sections of their feature (U7).
8. Every option declares its name (`[PartyFeatureOption]`, `[PartyClientFeatureOption]`, opt-in or `OptOut = true`), no option
   has an `Initialize`: each one reads its `IConfiguration` in its constructor; no
   `ClientFeature.InitializeOptions` override is left (U8).
9. No package reference to a former name of U9 is left, no `CK.Engine.TypeCollector` nor `CK.Testing.AppIdentity.Cris` namespace (U9).
10. No `AddTenantDomainAsync`, `AddPartiesAsync` nor `AddedDynamicParties` is left: the tenant domains are configured (U10).
11. No `"EmailSender"`, `"MailSenderRemote"` nor `"Smtp"` key, no relay `"MailSender": true` (it is `"MailRelay"`), no reference to CK.AppIdentity.MailSender.* or CK.IO.MailSender: the senders are named in `"MailSender"` (U11).
12. No `FluidAspectConfiguration` is left (U12).
13. No `PFeature` is left: `[IsModel]`, `[IsModelDefiner]`, `[RemoveModel]` (U13).
14. The database is `"RealObjects": { "SqlServer" }` in `ckonf.json`: no Setupable/SqlSetup aspect in a builder (U14).
15. Globalization is configured in the `"Singletons"` of an App of `ckonf.json` (U40), no `CK.Globalization.Engine` type in a `CKSetup.xml` (U15).
16. A repository with a central `ckonf.json` lists every AppContext in its `"AppContexts"` (each Builder is `{RootPath}/{Name}.Builder`, U30), and the Builders' `ckonf.json` start with the "Generated from" line (U16).
17. A fleet's party name uses `{Name}` or `{Index}`, its hosts are started with `--Instance`; an Opened fleet
    (`"MaxInstanceCount"`) trusts its dynamic instances by approval only; an Opened tenant template has a `"DomainName"`
    ending with `/{Name}` and the `"PartyName"` `"${Name}"`; a custom `ICoreKeyStore` implements `DeleteAllKeys`; no test
    starts the same party twice at once; a repository whose tests use `CreateRunningAspNetServerAsync`
    (CK.Testing.Engine.HttpEndpoint) ignores `/Tests/*/TestStore/` (U17).
18. No Opened remote template has an `"AutoTrustKey"` other than `"Never"`; a contributor that reads a section of the hosts at
    start declares it (`DeclareInitSection`) (U18).
19. A value that the application changes while it runs is a run property (`[ConfigurationSection]`, `[Run]`);
    its App references CK.Cris.DynamicConfiguration (and CK.AppIdentity.DynamicConfiguration), its builder the engine (U19).
20. No secret value is left in a configuration file: a handle `{ "$SECRET": "<Name>" }`, its value in `#Dev/Secrets.json`
    in development, `Secrets:<Name>` elsewhere (U20).
21. No family feature driver, `IAuthCenterSchemeConfiguration` nor `"AuthCenterOidc"`/`"AuthCenterPasskey"` key is left:
    the scheme families are options of the AuthCenter (U21).
22. The payload of every "Oidc" login provider implements `IOidcLoginPayload` (U22).
23. Each deployment (a `Deployment/#X` folder) writes its values per deployment, and its `ckonf.merged.json` is committed (U23).
24. The App projects of a central configuration are named after the identity of their party (U24).
25. A solution with deployments has its `Deployment/GenerateAssets.cs`; the builders that can't be deployed are left out (U25).
26. A "Passkey" section has
    no `"RpName"` without `"RpId"` nor any unknown key; a modeled type takes its model in its public constructor, a
    modeled feature driver specializes `ApplicationIdentityFeatureDriver<TModel>` (or the static one) and calls
    `GetModel( party )` (U29).
27. Every host's `Program.cs` is `return CK.Core.CKomposableAppHost.Run( args );`, every host project is `Microsoft.NET.Sdk`
    with `<OutputType>Exe</OutputType>`; a World that clones the stack clones CK-AppHost-Desktop; a desktop deployment
    enables the "DesktopNgApp" option of its client's "NgApp" (U31).
28. No `"Hosting"` has a `"RequestPath"` or a `"DevServerPort"` (they are `"NgApp"`'s), no `"Types"` entry is an object,
    every `"ListeningAddress"` is keyed by transport type, no `"MetricsCsv"`/`"MetricsInfluxDb"` is left, no KeyManagement
    local key is in a `"Defaults"`, no driver reads its section by hand (U32).
29. No `"ProjectCompileKeys"` is left, no host's run time configuration has a `[Compile]` value; each host has its
    generated `architecture.md`, committed (U33).
30. Every root key of an App that the code reads by hand is declared by the assembly that reads it,
    `[assembly: ConfigurationAnchor( "Name" )]` (U34).
31. Every TypeScript client declares `"TypeScript"` (its TypeScript keys), no `"NgApp"` has a TypeScript key, no
    `ClientInfo` nor `ClientDirectory` is left (U35).
32. An `[AlsoRegisterType<T>]` whose target may be excluded, or must stay optional, is an
    `[OptionalAlsoRegisterType<T>]` (U36).
33. No `[UnionType]`, `IUnionPocoType` nor `PocoTypeKind.UnionType` is left (U37).
34. No `IPocoDirectory` (nor its infos, `GetPocoDirectory()`, `FamilyInfo`) is left: the type system and `PocoStubs` (U38).
35. No code generator registers a Poco type: `[RegisterPocoType]` or an engine handler that takes the
    `PocoTypeSystemBuilder` (U39).
36. No reference to CK.Globalization.StObj, no App aspect (`[AppAspect]`, `IAppAspectApply`) and no `"Aspects"` key in
    an App are left; the sections of the singletons (`"Globalization"`, `"CrisExecutionHost"`) are in the `"Singletons"`
    of their App, a `"$LOCK"` on them starts with `Singletons:` (U40).
37. No `ForceRun`, `CanSkipRun`, `OnSkippedRun`, `RunSkipped`, `RunStatus.Skipped` nor `allowSkippedRun` is left (U41).
38. No `[ConfigurationModel]` is left: every model implements `IConfigurationModel`; no code handles a self model
    by hand (`ConfigurationOwner.TryGet`), no real object takes a model or has configuration properties without
    being a model (U42).
39. No reader of a singleton's section without `Singletons:` (`GetSection( "Singletons:Name" )`), no run property path without
    `Singletons:`, no `ConfigurationRunProperty.ConfigurationPath` is left; the hosts' `appsettings.json` are regenerated (U43).
40. The configurable real objects are configured in the `"RealObjects"` of their AppContext, never in an App; a real
    object that needs their values takes them in its `ConfigureServices` (U44).
41. No `"Aspects"` key at the root of a `ckonf.json`, of an AppContext or of a deployment, no AppContext aspect type,
    no `SqlServerAspect`; no reader of `"SqlServer:DefaultDatabaseConnectionString"`: it is
    `"RealObjects:SqlServer:DefaultDatabaseConnectionString"`; the hosts' `appsettings.json` are regenerated (U45).
42. An engine that needs a secret at build time reads its real object with `GenContext.TryReadBuildConfiguration` (U46).
43. No `TypeActivation` nor `Activation` reader is left: the opt-out declarations say `OptOut = true`, the singletons and
    the real objects are never `false` (U47).
44. Every AuthCenter lists the options that it uses: "Password", "Passkey", "Oidc", "Weak", "PasswordLost",
    "UserInvitation" (U48).
