# Migrating from explo/cris-auth to explo/uc

This guide lists what a repository (or a World) that uses the packages of the **`explo/cris-auth`** branch must change
to move to the packages of the **`explo/uc`** branch: the Unified Configuration (one configuration, `ckonf.jsonc`, read
by configuration models from the builder to the run time hosts) and what it changed in the parties. Apply
[the cris-auth guide](v2026.282-to-explo-cris-auth.md) first.

The items are in the order a repository applies them:
- **U1 to U6, the packages and the engine:** the renamed packages, the Poco type system, the engine run.
- **U7 to U13, the builders and the hosts:** `ckonf.jsonc`, the central configuration, the deployments, the hosts.
- **U14 to U21, the configurable types:** the configuration models, the singletons and the real objects, the levels,
  the run properties, the secrets.
- **U22 to U41, the parties:** the "AppIdentity" section, the features and their options, the client features, the
  tenants and the fleets, the enlistment, the mail and the AuthCenter.
- **U42, the TypeScript engine:** its targets are the TypeScript clients, the TypeScript aspect is gone, the TypeScript
  attributes are engine attributes.
- **U43, the client applications of "/.cris":** each one has a Cris frontier.
- **U44, the Poco types of `[AlsoRegisterType]`:** `[RegisterPocoType]` is gone, `[RegisterTypeScriptType<T>]`.
- **U45, the spaces:** an Angular package is an `[NgPackage]`; a client has the types of a space through its feature.
- **U46, the set of a client:** its features are declared by their keys only; its `"Types"` are the types of its spaces (packages: a Poco type travels by the frontier); TypeScript settings are code.

Each item has a **Detect** step (what to search for: it is meant to be scripted), the **Do** step, the **Behavior** (what
changes at build time and at run time) and a **Check**. A new item (nothing to migrate) says it is new: apply it when
the repository wants the capability.

## Contents

| Id | Area | Breaking? |
|---|---|---|
| [U1](#u1-the-renamed-and-retired-packages) | The renamed and retired packages: `CK.Testing.Engine.*`, CK.TypeCache and CK.TypeSet; CK.Globalization.StObj, CK.AppIdentity.Configuration, CK.AppIdentity.Hosting and CK.Cris.TypeScript retired (the identity of the host is generated code) | Yes (the package references, two namespaces, `AddApplicationIdentityServiceConfiguration`) |
| [U2](#u2-pfeature-is-renamed-model) | "PFeature" is renamed "Model": `[IsModel]`, `[IsModelDefiner]`, `[RemoveModel]` | Yes (the `AssemblyInfo.cs` that use them) |
| [U3](#u3-the-poco-type-system-the-union-types-and-ipocodirectory-are-gone-ckpocoengine) | The Poco type system: the union types and `IPocoDirectory` are gone, CK.Poco.Engine is locked before the code generation | Yes (code generators only) |
| [U4](#u4-optionalalsoregistertypet) | `[OptionalAlsoRegisterType<T>]`: a type brings another one when it can | No (new) |
| [U5](#u5-the-engine-run-is-never-skipped-the-legacy-aspects-are-created-in-the-run) | The engine run is never skipped (`ForceRun`, `CanSkipRun`, `RunStatus.Skipped` are gone); the legacy aspects are created in the run | Yes (the code that names them) |
| [U6](#u6-the-fluid-aspect-is-gone) | The Fluid aspect is gone: the engine of a template package checks its templates | Yes (the builders and tests that configure it) |
| [U7](#u7-the-builders-configuration-ckonfjsonc-the-hosts-appsettingsjson-are-projections) | The builder's configuration is `ckonf.jsonc` (its App or Apps, their party, the client applications); the hosts' `appsettings.json` are generated | **Yes** (the builders, the hosts' configuration) |
| [U8](#u8-the-central-configuration-of-a-solution-the-names-of-the-apps) | The central configuration of a solution (`"AppContexts"`, the remotes that are Apps); the name of an App is its party name | No (optional); the projects of a central configuration are named after their party |
| [U9](#u9-the-deployments) | The deployments: the overlays of `Deployment/`, the values per deployment | No (new) |
| [U10](#u10-the-assets-of-the-deployments) | The assets of the deployments: `Deployment/GenerateAssets.cs`, one published host per deployed App | No (new) |
| [U11](#u11-the-architecturemd-of-a-host) | The `architecture.md` of a host; `appsettings.json` has the run time keys only | Yes (a `"ProjectCompileKeys"` key; commit the generated files) |
| [U12](#u12-a-host-runs-with-ckomposableapphostrun-a-package-of-the-app-can-run-it) | A host runs with `CKomposableAppHost.Run`; a package of the App can run it (DesktopNgApp) | **Yes** (`RunAsync` is gone, a host project is a plain executable) |
| [U13](#u13-the-host-sections-assembly-configurationhostsection) | The host sections: `[assembly: ConfigurationHostSection]` | No (new); a warning of the configurator |
| [U14](#u14-a-section-is-read-by-a-configuration-model) | A section is read by a configuration model (`IConfigurationModel`), key by key along the `"Defaults"`, validated | **Yes** (the Oidc schemes, the MailKit senders; the unknown keys) |
| [U15](#u15-the-configurable-singletons-and-the-configurable-real-objects) | The configurable singletons (`[ConfigurableSingleton]`) and the configurable real objects (`[ConfigurableRealObject]`) | No (new) |
| [U16](#u16-globalization-is-the-globalization-singleton) | Globalization is the "Globalization" singleton (CK.Globalization.Abstractions) | **Yes** (the package reference, a `CKSetup.xml`) |
| [U17](#u17-the-database-is-the-sqlserver-real-object-of-ckonfjsonc) | The database is the "SqlServer" real object of `ckonf.jsonc` | **Yes** (the builders, the run time connection string) |
| [U18](#u18-the-configuration-levels-and-lock) | The configuration levels (`[Compile]`, `[Init]`, `[Run]`) and `"$LOCK"` | Behavior (the burnt values) |
| [U19](#u19-the-run-properties-and-the-dynamic-configuration) | The run properties and the dynamic configuration | No (new) |
| [U20](#u20-the-secrets) | The secrets: the `{ "$SECRET": "<Name>" }` handles, `ConfigurationSecretValue` | No (new); behavior (no secret value in a configuration file) |
| [U21](#u21-gencontexttryreadbuildconfiguration-the-whole-model-of-a-real-object-at-build-time) | `GenContext.TryReadBuildConfiguration`: the whole model of a real object at build time | No (new) |
| [U22](#u22-the-appidentity-section-keyed-remotes-and-tenants-the-configuration-models-of-the-parties) | The "AppIdentity" section (was "CK-AppIdentity"): keyed `Remotes` and `Tenants`, the configuration models of the parties | **Yes** (configuration, the configuration classes, the tests) |
| [U23](#u23-the-features-are-declared-by-their-key-allowfeatures-and-disallowfeatures-are-gone) | The features are declared by their key: `AllowFeatures` and `DisallowFeatures` are gone | Yes (configuration) |
| [U24](#u24-the-feature-drivers-declare-their-feature-partyfeature) | The feature drivers declare their feature: `[PartyFeature]` (opt-in, `OptOut`, `LocalOnly`) | Yes (the feature drivers, the client features, the tests) |
| [U25](#u25-the-description-of-a-party-is-intrinsic) | The description of a party is intrinsic: `PartyDescriptionFeatureDriver` is gone | Yes (the tests) |
| [U26](#u26-the-keys-of-a-party-are-a-closed-set) | The keys of a party are a closed set: the settings move into their feature's section | Yes (configuration) |
| [U27](#u27-an-option-declares-its-name-and-takes-its-model) | An option declares its name and takes its model | Yes (the options, their owners) |
| [U28](#u28-the-client-features) | The client features: a `PartyClient` is a bag of client features ("TypeScript", "NgApp", "Hosting") | Yes (the code that builds or reads clients) |
| [U29](#u29-the-typescript-client-feature) | The "TypeScript" client feature: the TypeScript keys of a client | **Yes** (the TypeScript keys of `"NgApp"`, `ClientInfo`) |
| [U30](#u30-one-httpendpoint-per-local-party) | One HttpEndpoint per local party | Yes (configuration, the configuration of the endpoint) |
| [U31](#u31-a-section-is-read-only-through-its-owners-model) | A section is read only through its owner's model; `StrictConfigurationMode` | **Yes** (configuration, a driver that reads its section by hand) |
| [U32](#u32-no-tenant-domain-is-added-from-a-free-configuration-at-run-time) | No tenant domain is added from a free configuration at run time | Yes (the code that adds tenants, the tests) |
| [U33](#u33-the-fleets-and-the-templates-of-parties) | The fleets and the templates of parties; the Opened templates; a local party runs in one process at a time | Yes (a custom `ICoreKeyStore`); behavior |
| [U34](#u34-the-pre-authorized-enlistment-ticket) | The pre-authorized enlistment ticket | No (new) |
| [U35](#u35-the-routes-are-gone-a-system-is-a-star-around-its-authentication-center) | The routes are gone: a System is a star around its Authentication Center | Yes (`RouteHosts`, the route APIs) |
| [U36](#u36-the-dataprotection-key-ring-is-in-the-store-of-the-party) | The DataProtection key ring is in the store of the party | Yes (a store created before: delete it in development) |
| [U37](#u37-the-objectmixer-feature-its-model-its-assemblies-opt-in) | The "ObjectMixer" feature: its model, its assemblies, opt-in | Yes (configuration) |
| [U38](#u38-the-mail-features-mailsender-mailrelay-and-mailbranding) | The mail features: "MailSender", "MailRelay" and "MailBranding" | Yes (configuration, the sender kinds, the relay packages) |
| [U39](#u39-the-scheme-families-and-the-other-options-of-the-authcenter-are-opt-in-options) | The scheme families and the other options of the AuthCenter are opt-in options | Yes (the references of an AuthCenter, configuration) |
| [U40](#u40-the-payload-of-the-oidc-login-provider-is-an-ioidcloginpayload) | The payload of the "Oidc" login provider is an `IOidcLoginPayload` | Yes (an "Oidc" login provider of its own) |
| [U41](#u41-the-cris-channel-of-a-remote-has-a-frontier) | The Cris channel of a remote has a frontier: what the remote can make the party execute | Yes (configuration) |
| [U42](#u42-the-typescript-clients-are-the-targets-the-typescript-aspect-is-gone) | The TypeScript clients are the targets of the TypeScript engine: the TypeScript aspect is gone, CK.Cris.TypeScript is retired, the TypeScript attributes are engine attributes | **Yes** (the tests that generate TypeScript, the TypeScript code generators, the TypeScript package specializations and extensions) |
| [U43](#u43-a-client-application-has-a-cris-frontier) | A client application has a Cris frontier: what it can send to "/.cris"; the `TypeFilterName` of the TypeScript clients is gone | Yes (configuration, raw requests) |
| [U44](#u44-registerpocotype-is-gone-alsoregistertypet-registers-the-poco-types) | `[RegisterPocoType]` is gone: `[AlsoRegisterType<T>]` registers the Poco types; `[RegisterTypeScriptType( typeof( T ) )]` becomes `[RegisterTypeScriptType<T>]` | Yes (the attributes) |
| [U45](#u45-the-spaces-an-angular-package-is-an-ngpackage) | The spaces: a type of a space that includes a type of another space must be in it too; an Angular package is an `[NgPackage]`; a client has the types of a space through the feature that declares it | Yes (the Angular packages, the `"Types"` of the clients) |
| [U46](#u46-the-set-of-a-client-its-features-by-their-keys-the-types-of-its-spaces) | The set of a client: its declared features are its roots (no feature type in its `"Types"`), its `"Types"` are the types of its spaces (no Poco type), `"*, Assembly"` brings the types of its spaces; no `"TypeScript": { "Types" }` (`[TypeScriptType]`) | Yes (the `"Types"` and `"ExcludedTypes"` of the clients, the TypeScript `"Types"`, the test helpers' types) |

## U1. The renamed and retired packages

"Engine" in a package name now means that the package generates and compiles C# code. The testing packages that run
the engine are named `CK.Testing.Engine.*`; the cache of the types and the type sets, which generate nothing (a
configuration tool can use them), lose "Engine". Five packages are retired.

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
| CK.Globalization.StObj (retired) | CK.Globalization.Abstractions (U16) | CK-Globalization-Engine, 4.0.0-0.uc |
| CK.AppIdentity.Configuration (retired) | CK.AppIdentity.Abstractions (the configuration models of the parties, U22) | CK-AppIdentity, 3.0.0-0.uc |
| CK.AppIdentity.Hosting (retired) | CK.AppIdentity (the `#Dev` folder; the identity of the host is initialized by the generated code: step 4) | CK-AppIdentity, 3.0.0-0.uc |
| CK.Cris.TypeScript (retired) | CK.TypeScript.Cris.AspNet (the TypeScript of the commands over HTTP, U42) | CK-Cris-TypeScript, 5.0.0-0.configurator |

CK.Testing.AppIdentity and CK.Testing.AppIdentity.TransportLayer keep their names (they don't run the engine).

Some types move to another package:
- **CK.AppBuilder and CK.AppDeployment** are produced by CK-AppBuilder (version line 37.0.1-0.uc), no longer by CK-StObj:
  a `<PackageReference>` only takes the new version.
- **The declarations of the configuration** are in **CK.Abstractions** (CK-Abstractions, 33.0.0-0.uc, `Configuration/`
  and `ConfigurationModel/`, namespace `CK.Core`): the configuration attributes (`IConfigurableTypeAttribute`,
  `[ConfigurableSingleton]`, `[ConfigurableRealObject]`, `[Configuration...]`), `IConfigurationModel`,
  `ConfigurationSecretValue`, `ICKomposableMap`.
- **The contracts of the party components** are in **CK.AppIdentity.Abstractions** (CK-AppIdentity, 3.0.0-0.uc,
  `PartyComponents/`, namespace `CK.AppIdentity`): `[PartyFeature]`, `[PartyFeatureOption]`, `IPartyComponent`,
  `IApplicationIdentityFeatureDriver`, `IPartyComponentOption<TOwner>`, with the configuration models of the parties
  (`AppIdentityConfiguration` and its parts, U22: they were in CK.AppIdentity.Configuration) and the rules of the facts
  of the clients (`ClientApplicationFacts.IsValidKey` and `IsValidValue`). CK.AppIdentity brings it.
- **The client applications of the parties** are a plugin of CK.AppIdentity: **CK.AppIdentity.PartyClient** has
  `[PartyClientFeature]`, `[PartyClientFeatureOption]`, `[PartyClientFact]` and the models of `"PartyClient"`
  (`PartyClientConfiguration`, `ClientConfiguration`); the App builder reads the clients with
  **CK.AppIdentity.PartyClient.Engine** (`PartyClientAppBuilderContributor`, U31).

**Detect:** a `<PackageReference>` to a name of the first column; `using CK.Engine.TypeCollector;`;
`using CK.Testing.AppIdentity.Cris;`; a `CKDEPRECATED` build error; `AddApplicationIdentityServiceConfiguration`,
`CKAppIdentityHostApplicationBuilderExtensions`.

**Do:**
1. Replace the package references (the second column, the version of its repository's line). A test project rarely
   references CK.TypeCache or CK.TypeSet directly: CK.Engine brings them. A package that declares a party component
   without referencing CK.AppIdentity references CK.AppIdentity.Abstractions.
2. `using CK.Engine.TypeCollector;` becomes `using CK.TypeCache;` (`GlobalTypeCache`, `ICachedType`, `AssemblyCache`,
   the engine attributes' implementations), plus `using CK.TypeSet;` where `BinPathTypeGroup` is used (the project must
   reference CK.TypeSet, directly or through CK.Engine).
3. `CK.Testing.AppIdentity.Cris` (the namespace of CK.Testing.AppIdentity.Cris: `RunningApplication`,
   `RunningApplicationPair`, the test commands) becomes `CK.Testing.Engine.AppIdentity.Cris`.
4. **`AddApplicationIdentityServiceConfiguration()` is gone** (CK.AppIdentity.Hosting): the generated code initializes
   the identity of the host (`ICKomposableMap.ConfigureHost( builder )`, that CK.AppHost calls: a host has nothing to
   do). A test that builds a host with the generated map calls it after the registration of the map:

   ```csharp
   builder.Services.AddStObjMap( TestHelper.Monitor, map );
   map.ConfigureHost( builder );
   ```

   A test without generated code calls `builder.AddAppIdentityConfigurationForTests()` (CK.Testing.AppIdentity): it
   registers the configured `"AppIdentity"` singleton and initializes the identity. A `PreserveAssemblyReference` of
   `CKAppIdentityHostApplicationBuilderExtensions` names `CK.AppIdentity.AppIdentityHost`.

The helpers of the other testing packages stay in the `CK.Testing` namespace: their consumers change only the
package reference.

**Behavior:** the last version of CK.Testing.StObjEngine, CK.Testing.AspNetServer, CK.Testing.SqlServerEngine,
CK.Testing.SqliteEngine, CK.Testing.TypeScriptEngine, CK.Testing.AppIdentity.Cris, CK.Globalization.StObj,
CK.AppIdentity.Configuration, CK.AppIdentity.Hosting and CK.Cris.TypeScript is a tombstone: a project that
depends on it, directly or not, fails with a `CKDEPRECATED` error that names the replacement. The generated
`jest.config.js` of the TypeScript tests changes its comment ("CK.Testing.Engine.TypeScript uses this"): a build impact
to commit. The `#Dev` folder of a development solution (`#Dev/Start.ps1`, the manifests of the parties) comes with
CK.AppIdentity. The generated map gives the .NET environment of the host (`ICKomposableMap.EnvironmentName`: U12).

**Check:** no name of the first column is left in a `.csproj`, no `CK.Engine.TypeCollector` in the code and no
`AddApplicationIdentityServiceConfiguration`; the repository builds. Every repository of the World is migrated this way.

## U2. "PFeature" is renamed "Model"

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

## U3. The Poco type system: the union types and `IPocoDirectory` are gone, CK.Poco.Engine

Three changes of the Poco type system, each with its steps.

### U3.1. The Poco union types are gone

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

### U3.2. `IPocoDirectory` is gone: the Poco type system describes the families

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

### U3.3. The Poco type system is built and locked before the code generation (CK.Poco.Engine, CK.Engine.Core)

The Poco type system leaves the legacy engine: it is the package **CK.Poco.Engine** (CK-Engine, the CK-Engine version
line), its contracts (`IPocoType`, `IPocoTypeSystem`, `IPocoTypeSystemBuilder`, the type sets, the visitors) included,
in the same namespace `CK.Setup`. It is a product of the engine handlers (CK.Engine.ReaDI): the builder of each App
is created by the collect, the handlers that take it register their types, then it is locked, **before** the legacy
code generation. The scopes of the engine run (`GenContext`, `AppGenContext`) and the burnt values
(`CompiledConfigurationBuilder`) are in the package **CK.Engine.Core** (CK-Engine), same namespace.
`[ExternalName]` moves to CK.Abstractions (same namespace `CK.Core`); `[RegisterPocoType]` is gone (U44). The models and
the applications don't change.

**Detect:** a code generator that registers a type in the `IPocoTypeSystemBuilder` (`Register`, `RegisterOblivious`,
`SetNotSerializable`, `SetNotExchangeable`) during its `Implement`; `CreateAutomaticServices( alterPocoTypeSystem: ... )`;
a package reference to CK.StObj.Model only for `[ExternalName]`.

**Do:**
- A type to register: `[AlsoRegisterType<T>]` on a type of the package (U44), or an engine handler that takes the
  builder of the App. From CK.Poco.Engine's `PocoTypeSystemHandler`:

  ```csharp
  [ReaDI]
  public void RegisterAlsoTypes( IActivityMonitor monitor, AppGenContext app, PocoTypeSystemBuilder builder )
  ```

- `CreateAutomaticServices` has no `alterPocoTypeSystem`: register the types with `[AlsoRegisterType<T>]`.

**Behavior:**
- The type system is locked before the legacy code generation: a code generator that registers a type in its
  `Implement` fails (the builder is locked). `[WaitFor] IPocoTypeSystem` and `IPocoSerializationServiceEngine` are
  satisfied at the first pass.
- The support types of the Pocos (`ImplementPocoRequiredSupport`) are computed after every registration: a generated
  `G0.cs` may contain support types that were missing.

**Check:** the engine runs; no code generator registers a Poco type.

## U4. `[OptionalAlsoRegisterType<T>]`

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

## U5. The engine run is never skipped; the legacy aspects are created in the run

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

## U6. The Fluid aspect is gone

CK.Template.Fluid is a library: its templates need no engine aspect. The build-time check of the templates (a
`Res/Templates/*.liquid` resource that doesn't parse fails the build) is done by the engine of each template package
(`FluidTemplatePackageAttributeImpl`, CK.Template.Fluid.Engine), for every application that uses it.

**Detect:** `FluidAspectConfiguration` (`<Aspect Type="CK.Setup.FluidAspectConfiguration, CK.Template.Fluid" />` in a
`CKSetup.xml`, `EnsureAspect<FluidAspectConfiguration>()` in a test).

**Do:** remove it.

**Behavior:** the templates of every template package are checked, with or without configuration (they were checked
only when the aspect was configured).

**Check:** no `FluidAspectConfiguration` is left. CK-Ng-Admin (its sample) is migrated this way.

## U7. The builder's configuration: `ckonf.jsonc` (the hosts' `appsettings.json` are projections)

A builder ("XXX.Builder", run by `CKomposableAppBuilder` of CK.AppBuilder) manages an **AppContext**: what one engine
run builds, its **App** (or its **Apps**: an App is an "X.App"/"X.Host" pair, one process, its root party and its
tenants) and the **configurable real objects** that its Apps share (the database: U17). The builder can have a
`ckonf.jsonc`: the configuration of its AppContext, with the configuration of each host. The engine configuration is
deduced from it (an App is a BinPath of the engine), and the `appsettings.json` of each host is generated from it. A
builder without `ckonf.jsonc` works as before (its `CKSetup.xml`), but the help that added the client applications to
the host's `appsettings.json` (M14 of the cris-auth guide) is gone: migrate.

The file name is `ckonf.jsonc` (JSON with comments: the configurator edits them) everywhere: the builder's, the central
one (U8) and the deployments' (U9). `ckonf.json`, its former name, is still read when a folder has no `ckonf.jsonc`;
both in the same folder is an error. A tool that rewrites a `ckonf.json` writes a `ckonf.jsonc` and deletes the former
one (the generated files of the builders, the configurator, `ckli deps update`): rename the files with `git mv`.

**Detect:** a "XXX.Builder" project without `ckonf.jsonc`; a `CKSetup.xml` with `<BinPaths>`, `<TypeScript>` or
`<Globalization>`; a builder `Program.cs` that configures the engine (`EnsureDefaultTypeScriptAspectConfiguration`,
`EnsureAspect<...>`).

**Do:**

1. **Create `ckonf.jsonc` in the builder project.** The builder is named after its AppContext: "Front.Builder" manages
   the AppContext "Front" (a central configuration keys the AppContexts by this name: U8). Its single App,
   `"App": { ... }`, is its party: "$Front" (the name of an App is its party name; `"Name"` departs from it). An
   AppContext of several Apps (sharing their configurable real objects: one database) keys them by their name,
   `"Apps": { "$Back1": { ... }, "$Back2": { ... } }` (CK-Sample-MultiBinPath; an App of `"Apps"` has no `"Name"`, so a
   deployment overlay changes one App and keeps the others); `"App"` and `"Apps"` together are an error, the names are
   unique. The projects of an App are named after it without the `$`: the App
   "$Front" is the "../Front.App" project (its bin folder is the builder's: `bin/{Configuration}/{TargetFramework}`; its
   engine BinPath is "Front") and the "../Front.Host" project. `"AppProject"` and `"HostProject"` (relative to the
   `ckonf.jsonc` folder) depart from this convention; a path that leaves the solution's folder is an error. The content of
   the App is the host's `appsettings.json` (move it, with its comments) where the `"CK-AppIdentity"` section of the
   party becomes the `"AppIdentity"` section (its shape changes: U22), next to the other sections of the host
   (`Logging`, `CK-Monitoring`...); the features are declared by their key (U23). Plus the compile time keys below. From
   CK-Sample-MultiBinPath (`Backs.Builder/ckonf.jsonc`, before the sample moved to a central configuration, U8: this file
   is now generated from its root `ckonf.jsonc`):

   ```jsonc
   {
     // The configurable real objects of the AppContext are its root keys, by their name: its database ("SqlServer", set up by the build, shared by the two
     // Apps); its section is projected at the same root key in the hosts' appsettings.json ("SqlServer").
     "SqlServer": { "DefaultDatabaseConnectionString": "Data Source=.;Initial Catalog=MultiBinPathDB;Integrated Security=True;TrustServerCertificate=True" },
     "Apps": {
       // A basic configuration with all its defaults.
       "$Back1": {
         "AppIdentity": {
           "FullName": "Sample/MultiBinPath/$Back1/#Dev",
           // A web server: the "HttpEndpoint" feature (CK.AppIdentity.HttpEndpoint) starts the web application of its endpoint.
           "Local": {
             "HttpEndpoint": { "Urls": "http://localhost:5401" }
           }
         },
         "Logging": {
           "LogLevel": {
             "Default": "Warning"
           }
         },
         "CK-Monitoring": {
           "Console": true
         }
       },
       "$Back2": {
         ...
   ```

   The root of `ckonf.jsonc` has `"App"` (or `"Apps"`) and the sections of the configurable real objects of the
   AppContext, keyed by their name (U15); a root key that no App holds as a configurable real object is a build error. A
   solution of several builders can describe them in one central configuration instead (U8).

2. **Move the client applications into their declaration.** A client is a bag of client features. A
   `<TypeScript Name="X" ...>` of the BinPath (a client application served by its host) becomes the declared client
   `"AppIdentity:Local:PartyClient:X"` with:
   - **its type set:** the `Types` and `ExcludedTypes` of the `<TypeScript>` become the `"Types"` and `"ExcludedTypes"` of
     the client (a type is its assembly qualified name; the TypeScript settings of a type go to its `[TypeScriptType]`:
     U46). **The types drive:** a client with `"Types"` is restricted to them and to what
     they require, and a key doesn't bring its type in: such a client also lists its client features,
     `"CK.TypeScript.TypeScriptClientFeature, CK.TypeScript"` for `"TypeScript"`,
     `"CK.TS.Angular.NgAppClientFeature, CK.TS.Angular"` for `"NgApp"` and
     `"CK.TypeScript.HostingClientFeature, CK.TS.AspNet.Clients"` for `"Hosting"` (otherwise the build fails: the key names a
     type that is not a member of the set). The TypeScript engine reads the computed set: its TypeScript packages (the
     listed ones and what they require); a listed Poco type goes to the frontier of the client (U43, U46), the other
     listed types (the client features) are not TypeScript types. A client without `"Types"` has all the types of its App;
   - **its TypeScript, `"TypeScript"`** (the "ck-gen" folder of the client, CK.TypeScript: U29): the other attributes of
     the `<TypeScript>` become the keys of its model (`TypeScriptClientConfiguration`, all `[Compile]`: U18):
     `TargetProjectPath`, `DefaultTypeScriptVersion`, `IntegrationMode`, `InstallYarn`, `GitIgnoreCKGenFolder`,
     `AutoInstallJest`, `EnableTSProjectReferences`, `DefaultCulture`, `ActiveCultures` (a string or an array),
     the list `Barrels`. Without any of them: `"TypeScript": true`;
   - **its framework, `"NgApp"`** (an Angular application, CK.TS.Angular; it requires `"TypeScript"`: the client has it, write its key only for its settings): its web build, its
     model `NgAppConfiguration` (`[Compile]`). `Kind="DefaultApp"` becomes `"RequestPath": "/"` (an `App` needs nothing:
     its request path is `/{kebab-name}`, `"RequestPath"` sets another one), `DevServerPort` its `"DevServerPort"`.
     `"TypeScript": false` with `"NgApp"` is a build error;
   - **its hosting, `"Hosting"`** (CK.TS.AspNet.Clients): the client is served by its party. `UseDist="true"` becomes its
     `"UseDist": true` (a run time key); the options of the client move into it: `"Hosting": { "StaticFiles": { ... } }`.
     Without them: `"Hosting": true`.

   From CK-Sample-AspNetAuth (the Front, in its central configuration):

   ```jsonc
   "PartyClient": {
     // The application (the authentication, the profile, the home page), served at "/".
     "App": { "NgApp": { "RequestPath": "/", "DevServerPort": 4200 }, "Hosting": true },
     // A client application without authentication, served at "/mini-app/": it sends the IFrontInfoQCommand. It lists
     // its types (the types drive): the Cris client package (and what it requires), not the App's pages, authentication
     // and styles, and its client features (TypeScript, NgApp and Hosting: a key doesn't bring its feature in a restricted set).
     "MiniApp": {
       "Types": [
         "CK.Ng.Cris.AspNet.CrisAspNetPackage, CK.Ng.Cris.AspNet",
         "CK.Sample.Front.IFrontInfoQCommand, Auth3.Front.App",
         "CK.TypeScript.TypeScriptClientFeature, CK.TypeScript",
         "CK.TS.Angular.NgAppClientFeature, CK.TS.Angular",
         "CK.TypeScript.HostingClientFeature, CK.TS.AspNet.Clients"
       ],
       "NgApp": { "DevServerPort": 4201 },
       "Hosting": true
     }
   }
   ```

   Any other key of a client is an error. A client that no build feature handles (neither `"TypeScript"` nor a feature that requires it) is a build error. Two
   clients at the same request path are an error.

3. **Move the other BinPath settings:**
   - `<Globalization ActiveCultures="fr, en" />` becomes the "Globalization" singleton of the App, a root key of the App:
     `"Globalization": { "ActiveCultures": "fr, en" }` (or an array of culture names, U16). The configurable real objects
     (the database: U17) are root keys of the AppContext, shared by its Apps (U15);
   - the `Types`, `ExcludedTypes`, `CompileOption`, `GenerateSourceFiles` of a `<BinPath>` become keys of the App
     (`"Types": [ "Some.Type, Some.Assembly" ]`). The `Kind` of a type is dropped: a type of the stack declares its kind
     (the attributes and interfaces of CK.Abstractions), and an adapter package declares the kind of an external type
     (`[assembly: AddType( typeof( X ), kind )]`). An object in the `"Types"` is an error. Its `Assemblies` and
     `DiscoverAssembliesFromPath` are dropped, and they are an error in an App. **The packages of an App are the
     references of its App project**: its heads (its `PackageReference`s and `ProjectReference`s) and what they bring.
     Every Model that they bring is in its set. An explicit `Assemblies` list becomes references of the App project.
     Keep only the heads: a reference that another one brings is redundant, and the configurator offers to optimize it
     out. The `"Types"` of an App has single types only: a package (`"*, Assembly"`) or a pattern there is an error, and
     the configurator's fix makes the package a reference. In its `"ExcludedTypes"`, `"*, Assembly"` cuts a Model
     assembly, with the Models that only it brings; excluding a head that nothing else brings is a warning (remove its
     reference instead); a pattern other than `"*, Assembly"` is an error there;

4. **Trim the `CKSetup.xml`:** it may keep only the engine aspects that are not deduced yet and the global options. A
   `<BinPaths>` in it is an error; the `TypeScript`, `Globalization` and database aspects are deduced (remove them: U16,
   U17). A `CKSetup.xml` left without aspect is deleted.

5. **Simplify the builder's `Program.cs`:** what it configured is in the `ckonf.jsonc`:

   ```csharp
   return await CK.Setup.CKomposableAppBuilder.RunAsync();
   ```

6. **Reference the builder from each host:** a host references the builder of its AppContext (CK.AppHost: any
   referenced `*.Builder` project, or the one that `CKAppHostBuilder` names).

7. **Run the builder** (build the builder project): it writes the host's `appsettings.json` and `architecture.md`
   (U11). **Commit them**, with the `ckonf.jsonc`.

**Behavior:**
- **The host's `appsettings.json` is generated:** its first line is `// Generated from Front.Builder/ckonf.jsonc: do not
  edit.`, it is written when it changes, without the comments (they are in the `ckonf.jsonc`) and without the compile
  time keys (the type sets, the `[Compile]` values of the models: "TypeScript"'s and "NgApp"'s, burnt in the generated
  code, U18; the App keys, its `Name`; a feature whose keys are all compile time is written `true`). The
  `"AppIdentity"` section of the party, the sections of the singletons and of the configurable real objects and the
  other keys of the App are written at the same path. Edit the `ckonf.jsonc`, never the projection. The compile time
  choices are described next to it, in the host's `architecture.md` (U11). From CK-Sample-AspNetAuth
  (`Front/Auth3.Front.Host/appsettings.json`):

  ```jsonc
  // Generated from Front.Builder/ckonf.jsonc: do not edit.
  {
    "AppIdentity": {
      "FullName": "Sample/Auth3/$Front/#Dev",
      "Local": {
        "HttpEndpoint": {
          "Urls": "http://localhost:5300"
        },
        "PartyClient": {
          "App": {
            "Hosting": true
          },
          "MiniApp": {
            "Hosting": true
          }
        }
      },
      "Remotes": {
        "Auth3": {
          "AuthCenterRemote": true,
          "Address": "tcp:127.0.0.1:37300",
          "KeyManagement": {
            "AutoTrustKey": "Once"
          }
        }
      }
    },
    "Logging": {
  ```

- **The configuration is checked at build time:** the party of each App is validated when the builder runs (an
  invalid configuration fails the build), the keys and the App names are case insensitive (`Back1` and `back1` is a
  duplicate: an error), and an unknown key of the root is an error.
- **The order of the Apps means nothing:** the engine receives them sorted by name.
- **An App always discovers its folder:** a `<BinPath>` with single `Types`, no `Assemblies` and no
  `DiscoverAssembliesFromPath="true"` registered only these types; as an App, it has every Model that it references
  plus these types. `"Assemblies"` or `"DiscoverAssembliesFromPath"` in an App is an error ("The App '$Back' has
  "DiscoverAssembliesFromPath": an App has no such key, its packages are the references of its App project (remove
  it).").
- **A package in the `"Types"` of an App is an error:** "Invalid "...:Types:0": '*, CK.Cris.Authentication' is a
  package. The packages of an App are the references of its App project (its PackageReference
  'CK.Cris.Authentication'): its "Types" has single types only." The App's `architecture.md` says it: its type set is
  "The types of the Model packages that the App project references (its heads and what they bring).", then its single
  types and its exclusions.
- **An optimized-out reference comes at the version that the other references require**, until `ckli` realigns the
  versions of the solution.
- **The builder needs no new package:** the engines that deduce the configuration are the ones the builders already
  reference (`CK.AppIdentity.Engine`, M30 of the cris-auth guide; `CK.TS.Angular.Engine` for the "NgApp" clients, that
  brings `CK.TypeScript.Engine` for the "TypeScript" ones; `CK.Globalization.Engine`), in their versions of the
  `explo/uc` branch.

**Check:** the builder's log has "Reading '.../ckonf.jsonc'." and "written from 'ckonf.jsonc'"; the host's
`appsettings.json` starts with the "Generated" line; the generated code (`$StObjGen`) and the `ck-gen` of the client
applications are unchanged by the migration. CK-Sample-AspNetAuth (five builders, through its central configuration:
U8), CK-Sample-MultiBinPath (two Apps in one builder, with different references, through its central
configuration), the samples of CK-Ng-Admin, CK-Ng-User-UserProfile,
CK-Ng-Zorro-Contrib and CK-Observable-Domain are migrated this way.

## U8. The central configuration of a solution; the names of the Apps

A solution of several AppContexts (several parties) can describe them once: a `ckonf.jsonc` at the root of the
repository (its git root, next to `#Dev`). Each Builder then generates its own `ckonf.jsonc` from its AppContext before
reading it: the domain and the defaults shared by the Apps are written once, and a remote that is an App of the solution
is checked and completed. It is
optional: a repository without it is unchanged. With it, the name of an App is its party name and its projects carry the
domain of the solution.

**Detect:** a repository with several "XXX.Builder" projects whose `ckonf.jsonc` repeat the same domain, the same host
sections (`Logging`, `CK-Monitoring`), or whose `Remotes` name the parties of each other.

**Do:**
1. **Create the `ckonf.jsonc` at the root of the repository** (from CK-Sample-AspNetAuth, shortened):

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
         "SqlServer": { "DefaultDatabaseConnectionString": "Server=.;Database=CKSampleAuth3;Integrated Security=True;TrustServerCertificate=true" },
         "App": {
           "AppIdentity": {
             "Defaults": { "Transport": { "ListeningAddress": { "tcp": "127.0.0.1:37300" } } },
             "Local": { "AuthCenter": { ... } },
             "Remotes": {
               "Front": { "AuthCenterRemote": true, "KeyManagement": { "AutoTrustKey": "Once" } },
               "Worker": { "KeyManagement": { "AutoTrustKey": "Never" } }
             }
           }
         }
       },
       "Front": {
         "RootPath": "Front",
         "App": {
           "AppIdentity": {
             "Local": { "HttpEndpoint": { "Urls": "http://localhost:5300" } },
             "Remotes": { "Auth3": { "AuthCenterRemote": true, "Address": "tcp:127.0.0.1:37300", "KeyManagement": { "AutoTrustKey": "Once" } } }
           }
         }
       },
       "Worker": {
         "RootPath": "Worker",
         "App": { "AppIdentity": { "Remotes": { "Auth3": { "Address": "tcp:127.0.0.1:37300", "KeyManagement": { "AutoTrustKey": "Once" } } } } }
       }
     }
   }
   ```

   - **`"AppContexts"`** are keyed by their name: letters, digits, `_`, `-` and `.` (no `$`: it is not a party).
     `"RootPath"` (optional, empty: the root; relative to the root, downward only) is the folder of the Builder
     (`{RootPath}/{Name}.Builder`) and of the projects of the Apps; it is structural (a deployment doesn't write it). The
     entry of an AppContext is the content of its Builder's `ckonf.jsonc` (U7: the sections of its configurable real
     objects, `"App"` or `"Apps"`) without what the other keys give.
   - **The name of an App is its party name:** the single App of an AppContext is the AppContext name with a `$` before
     its last segment (`"Front"`: `"$Front"`, `"CK.Ng.Admin.Sample"`: `"CK.Ng.Admin.$Sample"`); an explicit name (its
     `"Name"`, or its key in `"Apps"`) has its `$` (`"$Back1"`), possibly after the segments of its domain relative to the `"Domain"`
     (`"Customers.$Acme"`: the party `$Acme` of `{Domain}/Customers`).
   - **`"Domain"`** (and `"Environment"`, `#Dev` by default) gives the `AppIdentity:FullName` of each App that doesn't
     write it: `{Domain}/{Party}/{Environment}`.
   - **`"GlobalDomainPrefix"`** (optional, only in the central `ckonf.jsonc`: a deployment can't write it) is the
     `"Domain"` or a prefix of it (whole parts). The projects of an App are named after the domain without this prefix,
     then the App name without the `$`: with `"Domain": "Sample/Auth3"` and `"GlobalDomainPrefix": "Sample"`, the
     projects of `$Front` are `Auth3.Front.App` and `Auth3.Front.Host` (an assembly name is global: it carries the
     identity of the solution); with the whole domain as prefix, they are `Front.App` and `Front.Host`. The engine
     BinPath of an App is named after its `.App` project (`Auth3.Front`). Without `"Domain"`, the projects are named
     after the App alone (`Front.App`).
   - **`"Defaults": { "App": { ... } }`** is merged in each App: an App's own value wins, the objects are merged.
   - **A remote is written in the `"AppIdentity:Remotes"` of its App** (or of a tenant domain of the App), keyed by its
     party name without its `$` (U22). Each side of a connection is a remote of its own. **A remote whose party name is the one of an App of the solution is that App** (its party name: its key with
     `$`, its `"PartyName"` or the party of its `"FullName"`; a fleet by its pattern, U33), unless it writes another
     domain (`"DomainName"`, the domain of its `"FullName"`): then it is another party (an external party, a party
     outside the solution). For a remote that is an App, the build:
     - writes the domain of the App in the entry when it is not the one of the level of the remote (a remote is in the
       domain of its level unless it writes it: the remote `"Acme"` of an App of `Sample` is the App `Customers.$Acme`,
       in `Sample/Customers`);
     - copies the size of a fleet in it (U33);
     - requires the other side: this App must have the party of the remote (the App, or the tenant domain that declares
       it, with its `"DomainName"`) in its own `"Remotes"`, a connection between two Apps is declared on both sides (the
       remotes of an Opened tenant template are not concerned);
     - refuses a remote that names its own App (an App is not a remote of its own parties), and a remote that is an App
       in the central `"Defaults": { "App" }` (every App would have it, the App itself included).
2. **Move the comments into it.**
3. **Rename the Builders and the projects** in the `"RootPath"` of their AppContext: the Builder is
   `{RootPath}/{Name}.Builder` (named after its AppContext, not after an App), the `.App` and `.Host` projects follow the
   names above (the folders and the `.csproj` files, the `ProjectReference`s, the `.slnx`, the `package.json` scripts of
   the client applications that point at the Builder's `bin` folder (`ck-watch`), the assembly qualified names of the
   configuration (`"CK.Sample.Front.IFrontInfoQCommand, Auth3.Front.App"`), the tests that load a host
   (`Assembly.Load( "Auth3.Front.Host" )`), the `launchSettings.json` profiles). `"AppProject"` and `"HostProject"`
   (relative to the `"RootPath"`) depart from the convention.
4. **Delete the old manifests** of `#Dev/Parties` (named after the Host projects: `Auth3.Front.Host.json`); the build
   writes the new ones.
5. **Run the Builders** (a `ckli build` commits their `ckonf.jsonc` as build impacts) and commit them.

**Behavior:**
- **A Builder's `ckonf.jsonc` is generated** when the repository has a central configuration: its first line is
  `// Generated from ../../ckonf.jsonc: do not edit.`, it is written when it changes, without the comments, with the
  `"AppProject"` and `"HostProject"` of each App (the Builder doesn't know the domain of the solution). Edit the central
  file, never the projection.
- **Every Builder of the repository manages an AppContext of `"AppContexts"`:** otherwise its build fails ("The
  Builder ... manages no AppContext of the central configuration").
- **The names of the Apps are unique in the solution;** a root key that no package handles is an error (`Environment`
  is handled by CK.AppIdentity.Engine, `Domain` and `GlobalDomainPrefix` are the central configuration's). The keys of
  a remote are checked by the Builder of its App, like the rest of its party.
- An App whose explicit `FullName` (or `PartyName`) is not its party in its domain is an error. A project that doesn't
  follow the convention fails the build ("The project folder ... of the App ... doesn't exist (by convention: ...)"). A
  fleet's name is its party without the placeholder (`"$Worker"` for `$Worker-{Name}`); the placeholder of the fleet
  App in its templates is its party without `$` (`{Worker.Name}`).

**Check:** the Builders are `{RootPath}/{Name}.Builder` and their `ckonf.jsonc` start with the "Generated from" line;
the build succeeds; the configurator shows the AppContexts. CK-Sample-AspNetAuth (five AppContexts, eight remotes that are Apps) and
CK-Sample-MultiBinPath (one AppContext of two Apps, its Builder at the root: no `"RootPath"`; the whole domain as
`"GlobalDomainPrefix"`: its projects keep their names, `Back1.App`) are migrated this way.

## U9. The deployments

A solution with a central configuration (U8) may describe its deployments: its `ckonf.jsonc` is the development one
(`#Dev`), each other deployment is a folder of its `Deployment` folder (next to the central `ckonf.jsonc`), an overlay of
it. It is new: a solution without `Deployment` folder is unchanged.

**Detect:** a solution whose configurations of another environment are kept by hand (an `appsettings.Production.json`,
a copy of the `ckonf.jsonc`).

**Do:**
1. **A deployment is a folder whose name starts with `#`** (its environment); the folders above it are its domain
   (none: the central domain). Its `ckonf.jsonc` is a JSON Merge Patch (RFC 7396) of the central configuration: an object
   merges, `null` removes, any other value (an array included) replaces. From CK-Sample-AspNetAuth's
   `Deployment/#Production/ckonf.jsonc` (shortened):

   ```jsonc
   {
     "Deployment": { "AppContexts": [ "Front", "Admin", "Worker", "Worker2" ], "Publish": { "RuntimeIdentifier": "linux-x64" } },
     "AppContexts": {
       "Auth3": {
         "SqlServer": { "DefaultDatabaseConnectionString": { "$SECRET": "Auth3:Database" }, "$LOCK": null },
         "App": {
           "AppIdentity": {
             "Defaults": { "Transport": { "ListeningAddress": { "tcp": "0.0.0.0:37300" } } },
             "Local": { "AuthCenter": { "Passkey": { "RpId": "sample.example.com" } }, "MailSender": { ... } }
           },
           // No demo data in production.
           "Demo": null
         }
       },
       "Front": {
         "App": {
           "AppIdentity": {
             "Local": {
               "HttpEndpoint": { "Urls": "http://*:5300" },
               "KeyManagement": { "EnlistTicket": { "$SECRET?": "Enlist:Front" } }
             },
             "Remotes": { "Auth3": { "Address": "tcp:auth3.sample.example.com:37300", "KeyManagement": { "AutoTrustKey": "Never" } } }
           }
         }
       }
     }
   }
   ```

   `"$BASE": "#Production"` overlays another deployment instead of the central configuration. `"Domain"` and
   `"Environment"` can't be written (the path gives them); `Deployment/#Dev`, a path that spells the central domain and
   a `.` in a domain part are errors; `Deployment/Assets`, the folders whose name starts with `.` and the folders without
   a `#` folder below them are ignored. The `"Deployment"` key is the settings of the assets (U10).
2. **Mark what each deployment must write itself** in the central configuration: `"$PER_DEPLOYMENT"` on any object, an
   array of patterns relative to it (from CK-Sample-AspNetAuth's `ckonf.jsonc`):

   ```jsonc
   "App": {
     "$PER_DEPLOYMENT": [ "Demo", "AppIdentity:Local:MailSender", "AppIdentity:Local:AuthCenter:Passkey:RpId", "AppIdentity:Remotes:*:KeyManagement:AutoTrustKey" ],
     ...
   },
   ```

   The packages declare theirs with `[ConfigurationPerDeployment]` on a property of their model (the `Urls` of the
   HttpEndpoint, from CK-AspNet's `HttpEndpointConfiguration`):

   ```csharp
   [ConfigurationPerDeployment]
   public IReadOnlyList<string>? Urls { get; init; }
   ```

   The `ListeningAddress` of the Transport and the `Address` of a remote are declared this way, the size of a fleet by
   the App builder; `AppConfiguration.AddPerDeploymentKey( path )` declares one for a reader of
   its own.
3. **Commit the `ckonf.merged.json`** that the builders write next to each overlay (a build impact of the first build:
   `ckli build --build-impacts commit`).

**Behavior:**
- Every builder run merges the deployments and writes their `ckonf.merged.json` when it changes (its first line lists its
  sources); the markers are build inputs, removed from every projection and from the merged files.
- A value per deployment that a deployment inherits (from the central configuration or from its base) instead of writing
  it in its own overlay (`null` counts) fails the build: "The deployment '#Production' inherits "...": a value per
  deployment is written by the deployment itself". An array or a `null` of the overlay writes everything below it.
- CKli warns that a `Deployment` folder without `GenerateAssets.cs` is ignored by its build: the assets of the
  deployments are U10.

**Check:** the build succeeds; each deployment folder has its `ckonf.merged.json`, committed. CK-Sample-AspNetAuth
(`#Production`) is migrated this way.

## U10. The assets of the deployments

The deployments of U9 are built: CKli runs `Deployment/GenerateAssets.cs` after the build of the repository (the
version as its argument), and the assets of each deployment are part of the release: one per App by default
(`Production-Auth3.Front.zip`, a zip of `Deployment/Assets/Production-Auth3.Front`), one per deployment with
`"Deployment": { "SingleZipAsset": true }` (`Production.zip`, a folder per App in it). CKli runs it on demand (`ckli build --with-assets`, and always for `ckli publish`). It is new: a solution without
`GenerateAssets.cs` is unchanged.

**Detect:** a solution with deployments (U9) whose hosts are published by hand.

**Do:**
1. **Write `Deployment/GenerateAssets.cs`** (CK.AppDeployment, a package of CK-AppBuilder):

   ```csharp
   // Run by CKli after the build of the repository (in this folder, the version as the first argument): builds the
   // deployments of this folder (CK.AppDeployment), their published hosts in Assets/{deployment} (one release asset each).
   #:package CK.AppDeployment@37.0.1-0.uc.1.ci.74

   return await CK.Setup.AppDeployment.RunAsync( args );
   ```

   CKli upgrades the `#:package` version (CKli 0.55) and runs the script with the local feed.
2. **Write `Deployment/.gitignore`** with `Assets/` (CKli creates it otherwise: a build impact).
3. **Choose the deployed AppContexts** when not all of them can be deployed: an AppContext whose engine sets up a
   database at build time (the "SqlServer" real object) fails in the build of a deployment. From CK-Sample-AspNetAuth's
   `Deployment/#Production/ckonf.jsonc`:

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
   packaging, U12): the deployment names them, `GenerateAssets.cs` gives their versions. From CK-Configurator:

   ```jsonc
   // Deployment/#Production/ckonf.jsonc
   "Deployment": { "Apps": { "$Configurator": { "Packages": [ "CK.Ng.AppHost.DesktopNgApp" ] } } }
   ```

   ```csharp
   // Deployment/GenerateAssets.cs
   #:package CK.AppDeployment@37.0.1-0.uc.1.ci.76
   // The packages that the deployments add to their Apps (Deployment:Apps:{App}:Packages) and the engines they require: a comment for "dotnet" (nothing
   // is restored for this script), a package reference of the solution for CKli (upgraded to the World's version).
   //ck-package CK.Ng.AppHost.DesktopNgApp@0.0.1-0.uc.0.ci.40
   //ck-package CK.AppHost.DesktopNgApp.Engine@0.0.1-0.uc.0.ci.40

   return await CK.Setup.AppDeployment.RunAsync( args );
   ```

   `"Packages"` lists package identifiers only (a version is an error); the engines they require are added to the
   generated builder from their `//ck-package` line. A `//ck-package Name@Version` line is a comment
   for `dotnet` (nothing is restored for the script) and a package reference of the solution for CKli 0.61 or later:
   it orders the builds, is upgraded to the World's version, and a new version of the package triggers a build. A
   listed package without its line is an error, so is a line without version. The added packages are packages of the
   App: they are references of the wrapper project of its App project.

**Behavior:**
- For each deployment and deployed AppContext, CK.AppDeployment copies its Builder and the hosts of its Apps (the files git
  tracks) in `Deployment/.build/{AssetName}/` (ignored by git; `#Production` is `Production`, `Paris/Shop/#Staging` is
  `Paris.Shop.Staging`), the copied builder builds the deployment (`ckonf.deployment.json`: its `ckonf.jsonc` is the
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
- The remote templates of a fleet (the remotes that are the fleet App) follow its size (copied from the same merged
  configuration).
- A secret handle of a fleet App may use its placeholders (`{ "$SECRET": "Worker:{Name}:Key" }`: a secret per
  instance, resolved with the instance at start): the build checks the name of each instance, the manifest lists the
  names of each instance (`"Secrets"` of each configured one). A secret that the build itself needs has no placeholder.
- The build of a deployment never reads a secret that is not burnt (`GenContext.IsDeploymentBuild`, U21), never writes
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

**Check:** `ckli build --with-assets` produces the assets of each deployment
(`$Local/Assets/{Repo}/{Version}/Production-Auth3.Front.zip`...); a published host starts in the environment of its
deployment. CK-Sample-AspNetAuth and CK-Configurator (a desktop packaging) are migrated this way.

## U11. The `architecture.md` of a host

The host's `appsettings.json` is its run time configuration only: the compile time keys never pollute it. The choices
made at build time are described in a document generated next to it: `architecture.md`, the App described from its
content.

**Detect:** a hand-written run time configuration of a host (its user-secrets, an `appsettings.{Environment}.json`)
with a `[Compile]` value of a model: NgApp's `RequestPath`, `DevServerPort`, the keys of "TypeScript"...
(`"AppIdentity:Local:PartyClient:App:NgApp:DevServerPort"`).

**Do:**
1. Remove the `[Compile]` values from the run time configuration of a host: they are the build's (`ckonf.jsonc`), burnt
   in its generated code (U18). A test that starts a party without builder configures them (they are keys of the model).
2. Run the builders and **commit the generated `architecture.md`** of each host (next to its `appsettings.json`), like
   the projection: `ckli build --build-impacts commit` does it.
3. **A contributor of your own** (`IAppBuilderContributor`) describes what it handles:
   `AppConfiguration.AddArchitecture( title, markdown )` adds a section (a level 2 heading, its content at level 3 or
   below). `ConfigurationModelMarkdown.AppendTable( builder, description, model, writtenKeys, compileView )` (CK.ConfigurationReader)
   writes a model as a table (its `[Compile]` properties only with `compileView: true`), `*(default)*` on the keys that
   the configuration doesn't write. Never a secret value.

**Behavior:**
- **`appsettings.json` has the run time keys only:** the compile time keys are always removed (a feature whose keys are
  all compile time keys is written `true`). In a host, a `[Compile]` value of its run time configuration that differs
  from the burnt one is ignored with a warning (U18).
- **`architecture.md`** starts with `<!-- Generated from {Builder}/ckonf.jsonc: do not edit. -->`, then: the projects
  (the App, the Builder), the type set of the App, its configurable types by package, "The real objects" (their
  package, their type, their model), "The singletons" (`AppIdentity` is one: U22), the party (its full name, its
  remotes, its tenant domains, its configured features: their package, their options, the `[Compile]` values of their
  model), each client (its type set, its features), "The other root keys" (the sections that the host reads: U13). An
  empty section is not written. It is written only when it changes. A secret shows its `$SECRET` name only (a written secret value or a nested model holding a secret
  is never written).
- **A deployed host publishes its `architecture.md`** next to its executable (and `CK.AppHost.Published.json`): the
  deployment's generated Builder writes it from the deployment's configuration, with "The deployment" (the deployment,
  its bases, its publication properties, the names of its secrets, its values per deployment, the instances of a fleet:
  the facts of its manifest), and CK.AppDeployment ends it with "The publication" (the version, the build: its commit
  and date, the packages that the deployment adds and the engines added to the Builder).
- The `CKSetup.xml` path (a builder without `ckonf.jsonc`) is unchanged: no projection, no `architecture.md`.

**Check:** each host project has an `architecture.md` next to its `appsettings.json`, committed; no `appsettings.json`
has a `"RequestPath"` or a `"DevServerPort"`. CK-Sample-AspNetAuth, CK-Configurator, the samples of CK-Ng-Admin,
CK-Ng-User-UserProfile, CK-Ng-Zorro-Contrib and CK-Observable-Domain have them.

## U12. A host runs with `CKomposableAppHost.Run`; a package of the App can run it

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
   0.0.1-0.uc.0.ci.9 or later) to the App in a deployment (U10: `"Packages"` and its `//ck-package` line), and enable
   the "DesktopNgApp" option of the "NgApp" feature of the client that the window shows (its model:
   `DesktopNgAppConfiguration`, `Title`, `Width`, `Height`); the endpoint of the party is in process. From
   CK-Configurator's `Deployment/#Production/ckonf.jsonc`:

   ```jsonc
   "AppContexts": {
     "Configurator": {
       "App": {
         "AppIdentity": {
           "Local": {
             // No port: the endpoint is in process (the "Urls" of the development are removed).
             "HttpEndpoint": { "Urls": null, "InProcess": true },
             // The window shows the client application "App".
             "PartyClient": { "App": { "NgApp": { "DesktopNgApp": { "Title": "CK Configurator" } } } }
           }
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
- **The .NET environment of a deployed host is the one of its party:** the build of a deployment sets the
  `ICKomposableMap.EnvironmentName` of the generated map (CK.AppIdentity: `Sample/Auth3/$Front/#Production` is
  `Production`); CK.AppHost uses it unless the process gives one (`--environment`, `DOTNET_ENVIRONMENT`,
  `ASPNETCORE_ENVIRONMENT`). A development build leaves it null (the usual default). A map of your own (a test fake)
  implements it (null).
- The generated map configures the host (`ICKomposableMap.ConfigureHost( builder )`: the identity of the application,
  U1): CK.AppHost calls it once the map has registered its services.
- An `IAppHostRunner` is a real object (the generated code has it before the host is built): `IAppHostRunner.ConfigureHost`
  configures the builder of the host, `IAppHostRunner.Run` runs it, `IAppHostRunner.OnBuildFailure` is called when the host
  fails to build. An App has at most one runner (the engine refuses two).
- CK.AppHost sets `CKIsAppHost` in a host project: CK.AppHost.Desktop (a package of the App) makes such a host a `WinExe`
  (no console); a Builder that references the same App keeps its console.
- With CK.Ng.AppHost.DesktopNgApp, the host is run by `DesktopNgAppRunner` (CK.AppHost.DesktopNgApp): a native window
  (InfiniFrame, tested on Windows only) shows the client whose "NgApp" enables the "DesktopNgApp" option, at
  `app://localhost/`. The window opens with the title and the size of the option (read before the host starts:
  `PartyClientFeatureDriver.TryFindOptionModels`). The option requires the "Hosting" feature
  of its client and the "InProcess" option of the endpoint of the party (`"InProcess": true`, an endpoint with `"Urls"` is
  then an error): without them, it is a build error. Two clients of an App with the option are a build error (the window
  shows one client). The logs of the published application are in
  `{LocalApplicationData}/{Domain}-{Party}/Logs`, a failure is shown in the window, closing the window stops the host.
- A runner of your own specializes `DesktopHostRunner`: `GetWindowSettings( IServiceProvider services )` receives the
  services of the built host (not started).

**Check:** no `RunAsync` nor `Microsoft.NET.Sdk.Web` host is left; the hosts build and start. A desktop deployment
publishes a `WinExe` that opens its window.

## U13. The host sections: `[assembly: ConfigurationHostSection]`

A root key of an App is known: a structural key of the App (`Name`, `Types`, `ExcludedTypes`, `CompileOption`,
`GenerateSourceFiles`, `AppProject`, `HostProject`, `InstanceCount`, `Instances`, `MaxInstanceCount`), the section of a configurable singleton (`AppIdentity` (U22), `Globalization`...: U15),
or a **host section**: a section of the host's configuration that the code of a package reads by hand, declared by the
assembly that reads it with `[assembly: ConfigurationHostSection( "Name" )]` (CK.Abstractions, namespace `CK.Core`). It
is new: nothing breaks, but the configurator warns on an undeclared root key.

**Detect:** a root key of an App in a `ckonf.jsonc` that is none of the above, read by hand on the host's configuration
(`configuration.GetSection( "MySection" )`, `builder.Configuration["MySection:..."]`); the configurator's warning
"Unknown key '...' of the App: no package of the catalog declares it (a configurable singleton, or a section of the
host declared by [assembly: ConfigurationHostSection]). The build doesn't judge it: the host reads it."

**Do:** declare the section in the assembly whose code reads it, or make it a configurable singleton when a model
describes it (U15). From CK-TS-AspNet's `CK.TS.AspNet.Clients/AssemblyInfo.cs`:

```csharp
using CK.Core;

// The "Clients" section of the host's configuration, read by MapClients: "Clients:UseDist" and "Clients:{Name}:UseDist"
// override the "UseDist" of the client applications for a run. No model: a key per client application and a scalar in
// the same section.
[assembly: ConfigurationHostSection( "Clients" )]
```

Without more, the section is free JSON. `SchemaUri` names the JSON Schema that describes it (with its fragment when it
is a part of a document), and `[assembly: ConfigurationHostSection<TModel>( "Name" )]` describes it by the configuration
model (U14) that the code reads it with, never a second description of it. From CK-AspNet's `CK.AppHost/AssemblyInfo.cs`:

```csharp
[assembly: ConfigurationHostSection( "Logging", SchemaUri = "https://json.schemastore.org/appsettings.json#/definitions/logging" )]
[assembly: ConfigurationHostSection( "CK-Monitoring" )]
```

**Behavior:**
- The tools read the declarations from the packages of the host (whatever the type set of the App: the host project, the
  packages that a deployment adds). The configurator (CK-Configurator) gives a host section the role "HostSection"; any
  other unknown root key of an App is a warning. The build doesn't read them (a `"$LOCK"` on a host section still fails:
  U18); `architecture.md` lists them in "The other root keys" (U11).
- `"Logging"` and `"CK-Monitoring"` are declared by CK.AppHost (CK-AspNet), `"Clients"` by CK.TS.AspNet.Clients
  (CK-TS-AspNet).

**Check:** the configurator reports no "Unknown key '...' of the App" warning. CK-AspNet and CK-TS-AspNet declare
theirs this way.

## U14. A section is read by a configuration model

A configurable type (a configurable real object or singleton (U15), a feature driver, a client feature, an option of a
feature driver or of a client feature) receives its configuration as a **model**: a class whose properties are the keys
of its section, read and validated for it, and described as a JSON Schema for the tools (the configurator shows it).
Nothing reads a section by hand any more: an option takes its model or nothing (an `IConfiguration` parameter is an
error), a feature driver and a client feature get their model, the parties expose theirs (U22). The package
**CK.ConfigurationReader** (the new repository CK-ConfigurationReader, version line 0.0.0-0.uc) reads the models; its
README describes every rule.

**Detect:**
- An option whose constructor takes an `IConfiguration` (`configuration["Key"]`, `configuration.GetSection( ... )`, a
  `Read( IConfiguration )` helper that throws on an invalid value).
- A feature driver that reads its section in its setup (`LocalConfiguration.Configuration.TryGetSection( "XXX" )`,
  `party.Configuration`), a client feature driver whose `Create` reads its section.
- `"AuthCenter": { "Oidc": { "<Scheme>": { ... } } }` (the schemes are now in `"Schemes"`);
  `"MailSender": { "MailKit": { "<Sender>": { ... } } }` (the senders are now in `"Senders"`), a MailKit `"UseSsl"`;
  `MailSenderOption.ReadNamedSenders`, `MailKitOption.Read`.

**Do:**
1. **Reference CK.ConfigurationReader** in the project that reads a model by hand (a tool, a test), unless it comes
   through another reference (CK.AppIdentity and CK.AppBuilder bring it). A project that only declares a model needs
   CK.Abstractions.
2. **Declare the model:** a public concrete class that implements `IConfigurationModel` (CK.Abstractions, namespace
   `CK.Core`) with a parameterless constructor. Its keys are its public properties, declared or inherited, with a setter
   or an `init` accessor: `required` is required, nullable is optional, an initializer is the default; a get-only
   property is a derived member, not a key. The optional `Validate( IConfigurationValidationContext )` (the `Path` of
   the section, `Error` and `Warn`, messages in the invariant culture) reports what the types can't say; a model that can
   be specialized declares it `public virtual`, and an override calls the base one. From CK.AppIdentity.AuthCenter.Passkey
   (CK-AppIdentity-Transport):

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

   The property types: a basic value (string, bool, int, long, double, decimal, an enum by name, `TimeSpan`, `Guid`,
   `Uri`), a nested model, a list (an array, `IReadOnlyList<T>`, `IReadOnlyCollection<T>`, `IEnumerable<T>`) of values or
   models, a dictionary by name of models or of values (`IReadOnlyDictionary<string, TModel>`), an opaque
   `ImmutableConfigurationSection` (its consumer reads it; `[ConfigurationSchema( uri )]` names its JSON Schema: the
   `Kestrel` of the HttpEndpoint). A section whose keys are names (the schemes of an option) is a dictionary property
   (`"Oidc": { "Schemes": { ... } }`), never the model itself. The metadata of a property (CK.Abstractions): its level
   (`[Compile]`, `[Init]` by default, `[Run]`: U18), `[ConfigurationPerDeployment]` (U9), `[ConfigurationDefaults]`
   (its `DefaultsMode`, when it is not the one of its `[ConfigurationModel]`: U22). A secret is a property of type `ConfigurationSecretValue` (U20).
3. **Receive it: a configurable type has one configuration.** A type that is a model is its own model (a singleton, a
   configurable real object: U15). Otherwise the model is the parameter of its public constructor whose type is a model
   (at most one, and the type then has one public constructor). The option always receives a model: without a section,
   it has its defaults. From CK.AppIdentity.AuthCenter.Passkey:

   ```csharp
   [PartyFeatureOption( "Passkey" )]
   public sealed class AuthCenterPasskeyOption : IPartyComponentOption<LocalAuthCenterFeatureDriver>, IAuthCenterSchemeFamilyOption
   {
       public AuthCenterPasskeyOption( AuthCenterPasskeyOptionConfiguration configuration, IServiceProvider services )
   ```

   An option without configuration has no model parameter: a key under it is an unknown key.
4. **A feature driver** (one driver for all the parties, a model per party) designates its model by its base class,
   `ApplicationIdentityFeatureDriver<TModel>` or `ApplicationIdentityStaticFeatureDriver<TModel>` (CK.AppIdentity), and
   gets the model of a party with `GetModel( party )` (read before its setup, with its options). The model of an
   asymmetric feature is the one of its side: the Local side reads the local parties ("XXX"), the Remote side the
   remotes ("XXXRemote"). From CK.AppIdentity.HttpEndpoint (CK-AspNet):

   ```csharp
   [PartyFeature( "HttpEndpoint", LocalOnly = true )]
   public sealed class HttpEndpointFeatureDriver : ApplicationIdentityStaticFeatureDriver<HttpEndpointConfiguration>, IDevRunningStatusContributor
   ...
       var m = GetModel( ApplicationIdentityService );
   ```

   **A client feature** takes its model in its public constructor, and its driver specializes
   `ClientFeatureDriver<T, TModel>`: its `Create( monitor, client, model )` receives it. From CK.TS.AspNet.Clients
   (CK-TS-AspNet):

   ```csharp
   public HostingClientFeature( PartyClient client, HostingConfiguration model, IWebAppBuild build )

   public sealed class HostingClientFeatureDriver : ClientFeatureDriver<HostingClientFeature, HostingConfiguration>
   {
       protected override HostingClientFeature? Create( IActivityMonitor monitor, PartyClient client, HostingConfiguration model )
   ```

   **A type without model:** a feature driver specializes `ApplicationIdentityFeatureDriver` (or
   `ApplicationIdentityStaticFeatureDriver`), a client feature driver `ClientFeatureDriver<T>`
   (`Create( monitor, client )`): its keys are its options (U31).
5. **A model that owns components** declares them, never reads them: a `ConfigurationSlots` property decorated with
   `[ConfigurationSectionKinds( "Party", "Local" )]` receives the keys that the model doesn't describe (the features of a
   party: the section kinds are the `ParentSectionKind` of the configurable types, `IConfigurableTypeAttribute`), its
   owner reads each slot with the model of its type. A section of named instances of one model (the clients of a
   party) is an `IReadOnlyDictionary<string, TModel>` property decorated with `[ConfigurationEntries]`.
6. **A test that reads a model** uses `ConfigurationModelReader.TryRead<T>( section, path, collector, allowDefaults, out var model )`
   with `new UserMessageCollector( new CurrentCultureInfo( new TranslationService(), NormalizedCultureInfo.CodeDefault ) )`
   (CK.Globalization). A test without engine that registers a modeled option (`services.AddPartyComponentOptions`) or a
   modeled component (`services.AddPartyComponentDirectory`) gives it its model as the engine does.
7. **Move the Oidc schemes into `"Schemes"`** and the MailKit senders into `"Senders"`, remove `"UseSsl"` (below).

**Behavior:**
- **One configuration per type:** two model parameters, a model parameter in one of several public constructors, a level
  (`[Compile]`, `[Init]`, `[Run]`) on a property of a type that is not a model, a real object that is not a model and
  has a model parameter are errors of the engine run or of the App build. Two types may share a model class.
- **Key by key:** each key is taken from the nearest level that has it: the section in the party, then in each
  `"Defaults"` above it (a nested model key by key, a dictionary entry by entry, a list as a whole: U22). A configurable
  real object has only its own section. A list of values also accepts a comma separated string
  (`"ActiveCultures": "fr, en"`).
- **A model's section is a section, `true` or `false`:** `true` is the model with its defaults; `false` is no entry (an
  entry of a dictionary of models or of `[ConfigurationEntries]`: it removes an entry of a farther level) or the default
  of a nested model. Any other value is an error: "'{path}' must be a section, true or false." An empty value is an
  empty section.
- **A sealed section:** `"SealedSection": true` (a reserved key at any level, like `"Defaults"`) forbids any
  redefinition of the section by a nearer level (the own section, a nearer `"Defaults"`): what a `"Defaults"` seals, a
  dynamic party can't change.
- **Every error is reported, then the reading fails:** an unknown key of the section (the names of the owner's options
  and slots are not unknown keys), a missing required key, a value that can't be converted (the invariant culture:
  `"00:05:00"` for a `TimeSpan`), then the `Validate` of every model (a nested one, an item of a list and an entry of a
  dictionary too). A JSON `null` is not a value: a key without default is absent. A modeled option that fails fails the
  setup of the party (a warning outside `StrictConfigurationMode`: U31), a configurable real object fails the build.
- **The `[Compile]` values of a model are burnt** (U18): the build reads them, the run time model gets them from the
  generated code; the host's `appsettings.json` doesn't have them.
- **The description of a model** is read by reflection at build time (the App builder, the engines, the configurator); at
  run time, the engines generate it with the creation of the model (no reflection: an `[UnsafeAccessor]` calls its
  constructor and its `init` setters, so its initializers are its defaults). A type that is not a model (not a concrete
  class that implements `IConfigurationModel`, an unsupported property type, no parameterless constructor, a property
  that hides an inherited one) fails the engine run or the App build with the reason.
- **The types of the configuration:** the entry points take an `IConfiguration`; what the reader produces is an
  `ImmutableConfigurationSection` (an opaque property, `ConfigurationSlots.Owner`).
- **The models of the packages:** "HttpEndpoint" (`HttpEndpointConfiguration`: `Urls`, `Kestrel`, `DefaultEndpoint`)
  and its options "InProcess" and "ForwardedHeaders"; "AuthCenter" (`AuthCenterConfiguration`: the lifetimes
  of the sessions and of the tokens) and its options "Password" (`AuthCenterPasswordOptionConfiguration`), "Oidc" (`AuthCenterOidcOptionConfiguration`: **its schemes are in
  `"Schemes"`**, each one an `OidcSchemeConfiguration`), "Passkey" (an `"RpName"` without `"RpId"` and an unknown key
  are now errors), "PasswordLost" and "UserInvitation" (U39); "MailSender" (`MailSenderConfiguration`: its `"Default"`)
  and its option "MailKit" (`MailKitOptionConfiguration`: **its senders are in `"Senders"`**, each one a
  `MailKitSenderConfiguration`, at least one; **`"UseSsl"` is gone**: `"SocketOptions"`, MailKit's
  `SecureSocketOptions`, is `"Auto"` by default; `MailSenderOption.ReadNamedSenders` and `MailKitOption.Read` are gone,
  `MailKitSenderOptions.SocketOptions` is not nullable: U38). `HttpEndpointFeatureDriver` no longer takes the
  `PartyComponentOptionDirectory`, nor `LocalAuthCenterFeatureDriver` the `IServiceProvider`.

**Check:** no option takes an `IConfiguration`, no driver reads a section by hand; the engine runs (or the App builds),
the owner starts with its configuration, and the configurator shows the JSON Schema of the model in the detail of the
type. Every repository that declares a configurable type is migrated this way (CK-AppIdentity, CK-AppIdentity-Transport,
CK-AspNet, CK-Mailer, CK-TS-AspNet, CK-TS-Angular, CK-Metrics, CK-Object-Mixer...).

## U15. The configurable singletons and the configurable real objects

A type can be its own configuration model (U14), configured at the level where it lives:
- **a configurable singleton** (`IConfigurableSingletonAutoService` with `[ConfigurableSingleton( "Name" )]`,
  CK.Abstractions, namespace `CK.Core`): a singleton auto service of an App, configured by a root key of its App in
  `ckonf.jsonc` and by the same root key of the host's configuration. `GlobalizationConfiguration` ("Globalization":
  U16), `CrisExecutionHostConfiguration` ("CrisExecutionHost": U19) and `AppIdentityConfiguration` ("AppIdentity":
  U22) are singletons;
- **a configurable real object** (`IConfigurableRealObject` with `[ConfigurableRealObject( "Name" )]`, CK.Abstractions):
  a real object that models the external world that the Apps of an AppContext share, configured by a root key of the
  AppContext in `ckonf.jsonc` (next to its `"App"` or `"Apps"`) and by the same root key of the configuration of each
  host whose App holds it. `SqlServerConfiguration` ("SqlServer": U17) is one.

Both are dependency-free configuration objects: a public parameterless constructor, their public settable properties are
the keys of their section. The generated code creates them (a singleton) or takes them (a real object), sets their start
values from the host's configuration and validates them before anyone gets them; the behavior lives in the services and
the real objects that depend on them. It is new: a type that reads its settings by hand keeps working, but the tools
don't know its keys.

**Detect:** a service or a real object of an App that reads its settings by hand from the host's configuration (an
`IConfiguration` parameter of a constructor or of a `ConfigureServices`, `configuration["MySection:Key"]`); a section of
the host's configuration bound by hand (`services.Configure<T>( configuration.GetSection( ... ) )`).

**Do:**
1. **A setting of an App is a configurable singleton.** From CK-Sample-AspNetAuth's `Auth3.Auth3.App/DemoConfiguration.cs`:

   ```csharp
   [ConfigurableSingleton( "Demo" )]
   public sealed class DemoConfiguration : IConfigurableSingletonAutoService
   {
       public ConfigurationSecretValue? AlbertPassword { get; init; }

       public string? OidcScheme { get; init; }

       public string? OidcSub { get; init; }

       public void Validate( IConfigurationValidationContext context )
       {
           if( string.IsNullOrEmpty( OidcScheme ) != string.IsNullOrEmpty( OidcSub ) )
           {
               context.Error( $"'{context.Path}:OidcScheme' and '{context.Path}:OidcSub' go together: both, or none." );
           }
       }
   }
   ```

   It is configured by the root key of its name in the App (from the sample's central `ckonf.jsonc`):

   ```jsonc
   // The "Demo" configurable singleton of this App (DemoConfiguration, Auth3.Auth3.App): the demo data.
   "Demo": {
     "AlbertPassword": "pass"
   }
   ```

   The services that use it take it in their constructor: they receive it configured.
2. **What the Apps of an AppContext share is a configurable real object.** From CK-Database's
   `CK.SqlServer.Setup.Model/SqlServerConfiguration.cs`:

   ```csharp
   [ConfigurableRealObject( "SqlServer" )]
   [SqlServerEngine]
   public class SqlServerConfiguration : IConfigurableRealObject
   {
       public ConfigurationSecretValue? DefaultDatabaseConnectionString { get; init; }

       public IReadOnlyDictionary<string, SqlServerDatabaseConfiguration> Databases { get; init; } = new Dictionary<string, SqlServerDatabaseConfiguration>();
   ```

   It is configured by a root key of the AppContext (U17). A real object that needs its values takes it in its
   `ConfigureServices`: the values are set before any `ConfigureServices` is called (a `StObjConstruct` sees the
   initializers: the host's configuration doesn't exist yet). From `SqlDefaultDatabase`:

   ```csharp
   void ConfigureServices( StObjContextRoot.ServiceRegister r, SqlServerConfiguration configuration )
   {
       if( configuration.DefaultDatabaseConnectionString?.Value is string cs )
       {
           ConnectionString = cs;
       }
   }
   ```

3. **A specialization keeps the name of its base** (the attribute is inherited): it doesn't declare it again, it adds its
   keys and overrides `Validate` (U14). The model is the most specialized type: the only leaf class derived from the
   decorated one in the type set (two leaves are an error).
4. **The engine side**, if any, is an engine attribute on the type (`[SqlServerEngine]`, `[GlobalizationEngine]`) whose
   implementation reads the Compile view of the model (only its `[Compile]` values: the source of the generated code):
   `AppGenContext.TryReadConfiguration<T>( monitor, out model )` for a singleton, `GenContext.TryReadConfiguration<T>`
   for a real object (CK.Engine.Core, CK-Engine). False is an error (logged); true with a null model when the type is not
   in the App (or in the run). From CK.Globalization.Engine's `GlobalizationEngineAttributeImpl`:

   ```csharp
   [ReaDI]
   public GlobalizationSpace? StartSpace( IActivityMonitor monitor, AppGenContext app )
   {
       if( !app.TryReadConfiguration<GlobalizationConfiguration>( monitor, out var configuration ) ) return null;
   ```

   `GenContext.TryReadBuildConfiguration` reads the whole model of a real object for an action at build time (U21).
   The engine run receives the configuration of the AppContext: the `appContextConfiguration` of `CKEngine.RunAsync`
   (CK.Engine, CK-StObj; with `developmentSecrets` and `isDeploymentBuild`: U21) is any `IConfiguration` whose `"App"`
   (or the item of `"Apps"` of the BinPath) is the App, and whose other root keys are the real objects; a test gives it
   to configure a singleton or a real object (U16).

**Behavior:**
- **No activation:** a singleton applies in every App whose type set holds it, a real object in every App that holds it,
  with their defaults without a section; `"Name": false` is an error. One without the other (the interface without the
  attribute, or the reverse) is an error; a name without the attribute's name is an error.
- **The names share the root of the host's configuration:** a name can't be a structural key of an App or of an
  AppContext, nor the name of another configurable type of the App. A root key of the AppContext that no App holds as a
  configurable real object is a build error; a real object's key in an App is an error (the AppContext configures it,
  for all its Apps).
- **The build reads and validates the sections** (an invalid value, an unknown key: the build fails): a real object with
  the most specialized type of the whole AppContext (the leaves of its Apps must be on one chain of specializations),
  each App receiving the keys of its own type only. The `[Compile]` values are burnt, a `"$LOCK"` in the section
  restricts its values (U18), the secrets are declared (U20). The other values are written at the same root key in the
  host's `appsettings.json` (a section whose values are all burnt is not written); its `architecture.md` describes them
  ("The singletons", "The real objects": U11).
- **The start values are generated:** the generated code reads the root key in the `IConfiguration` of the startup
  services (the host's), sets the properties of the instance (a key that the configuration doesn't write keeps its
  initializer) and validates the model: no reflection at run time. An invalid value fails the start of the host. Without
  an `IConfiguration` in the startup services (a test without host), the initializers stay.
- `AppGenContext.TryReadConfiguration` refuses a configurable real object (it is read from the `GenContext`);
  `GenContext.TryGetRealObjects` and `AppGenContext.TryGetConfigurableTypes` give the configurable types of the run and
  of an App.

**Check:** the build succeeds; the hosts' `appsettings.json` have the sections of their singletons and real objects
(unless all their values are burnt) and their `architecture.md` "The singletons" and "The real objects". CK-Database
(`SqlServerConfiguration`), CK-Globalization-Engine (`GlobalizationConfiguration`), CK-Cris
(`CrisExecutionHostConfiguration`), CK-AppIdentity (`AppIdentityConfiguration`) and CK-Sample-AspNetAuth
(`DemoConfiguration`) declare theirs this way.

## U16. Globalization is the "Globalization" singleton

The back-end translations of an App are the **"Globalization" configurable singleton** (U15):
`GlobalizationConfiguration`, in the new package **CK.Globalization.Abstractions** (CK-Globalization-Engine, version
line 4.0.0-0.uc, its first build is 4.0.0-0.uc.4.ci.1: the 3.0.0 line has no CK.Globalization.Abstractions), with
`ILocalePackageAttribute` and `[LocalePackage]`. CK.Globalization.StObj is retired (U1). Its engine,
CK.Globalization.Engine, is a handler of the engine run that reads the configuration of the App:
`GlobalizationAspectConfiguration`, `GlobalizationBinPathAspectConfiguration` and their extension `GetActiveCultures()`
are gone.

**Detect:** a package reference to CK.Globalization.StObj; a `CKSetup.xml` with
`CK.Setup.GlobalizationAspectConfiguration, CK.Globalization.Engine` or a `<Globalization ActiveCultures="..." />`
BinPath element; `GlobalizationAspectConfiguration`, `GlobalizationBinPathAspectConfiguration`, `GetActiveCultures()`
in a test.

**Do:**
1. A package that carries back-end translations references **CK.Globalization.Abstractions** instead of
   CK.Globalization.StObj (from CK-UserManagement's CK.UserManagement). Before:

   ```xml
   <PackageReference Include="CK.Globalization.StObj" Version="3.0.0-0.uc.4.ci.113" />
   ```

   After: a `<PackageReference Include="CK.Globalization.Abstractions" ... />` in the version line of
   CK-Globalization-Engine, 4.0.0-0.uc. `[LocalePackage]` keeps its name and its namespace (`CK.Globalization`): the code
   doesn't change. Any attribute that implements `ILocalePackageAttribute` (an `IEmbeddedResourceTypeAttribute`) brings
   the server locales of the type it decorates, like `[LocalePackage]`.
2. Configure the singleton by the root key `"Globalization"` of the App in the builder's `ckonf.jsonc` and remove it
   from the `CKSetup.xml`. From CK-Ng-Admin's sample (`CK.Ng.Admin.Sample.Builder/ckonf.jsonc`):

   ```jsonc
   // The "Globalization" configurable singleton, a root key of the App: the back-end translations of the packages are merged for these cultures.
   "Globalization": { "ActiveCultures": "fr" },
   ```

   `"ActiveCultures"` is a comma separated string or an array of culture names, a `[Compile]` value (burnt: U18).
3. A test that configured Globalization with the engine configurations gives the configuration of its AppContext to the
   engine run (from CK-Ng-User-UserProfile's `UserPasswordLostTests`). Before:

   ```csharp
   configuration.EnsureAspect<CK.Setup.GlobalizationAspectConfiguration>();
   var globalization = configuration.FirstBinPath.EnsureAspect<CK.Setup.GlobalizationBinPathAspectConfiguration>();
   globalization.ActiveCultures = "fr";
   ```

   After:

   ```csharp
   var appContext = ImmutableConfigurationSection.CreateFromJson( "ckonf", """{ "App": { "Globalization": { "ActiveCultures": "fr" } } }""" );
   ...
   var engineRes = (await configuration.RunAsync( TestHelper.Monitor, appContextConfiguration: appContext )).ShouldNotBeNull();
   ```

   A test that only needs the cultures of the locale files gives nothing: the singleton applies with its defaults. A
   test whose types are explicit adds `typeof( GlobalizationConfiguration )` to its types when no assembly of the test
   brings CK.Globalization.Abstractions. A call to `GetActiveCultures()` is removed: the engine parses the configured
   cultures.

**Behavior:**
- Globalization applies in every App whose type set holds `GlobalizationConfiguration` (an App that references a package
  with `[LocalePackage]`): there is no activation any more. Without configured `ActiveCultures`, the cultures are the
  ones of the locale files of the packages (`Res/locales/{culture}.jsonc`): an App that didn't configure Globalization
  now merges its back-end translations, and a malformed locale file of its packages fails its build.
- A type decorated by an `ILocalePackageAttribute` that is not a resource group fails the build
  (`[LocalePackage] can only decorate an IResourceGroup or IResourcePackage: '...' implements neither.`).
- An unknown key of its section fails the build; `"Globalization": false` is an error.

**Check:** no reference to CK.Globalization.StObj (a `CKDEPRECATED` error names it), no `CK.Globalization.Engine` in a
`CKSetup.xml`. CK-UserManagement, CK-Ng-User-UserProfile, CK-Ng-Admin and CK-Sample-AspNetAuth are migrated this way.

## U17. The database is the "SqlServer" real object of `ckonf.jsonc`

The database is the "SqlServer" configurable real object (`SqlServerConfiguration`, CK.SqlServer.Setup.Model,
CK-Database: U15), found in the type sets of the Apps and configured by the root key `"SqlServer"` of the AppContext in
the builder's `ckonf.jsonc` (of its entry in a central configuration). The 3 steps setup (Setupable) is an
implementation detail of its engine (U21): it has no configuration of its own.

**Detect:** a `CKSetup.xml` with `SetupableAspectConfiguration` or `SqlSetupAspectConfiguration`; a builder's `Program.cs`
that calls `EnsureAspect<SetupableAspectConfiguration>()` or `EnsureAspect<SqlSetupAspectConfiguration>()`; a
configuration key `AppIdentity:Local:SqlServer:DefaultDatabaseConnectionString`.

**Do:**
1. Move the database configuration to the root of the builder's `ckonf.jsonc` (from CK-Ng-Admin's sample):

   ```jsonc
   "SqlServer": { "DefaultDatabaseConnectionString": "Server=.;Database=AdminSampleDB_LOCAL;Integrated Security=True;TrustServerCertificate=true" },
   ```

   The keys: `DefaultDatabaseConnectionString`, `Databases` (by logical name: `"histoDB": { "ConnectionString": "...",
   "AutoCreate": true }`), `GlobalResolution`, `IgnoreMissingDependencyIsError`; the connection strings are secrets
   (a handle: U20). Remove the `<Aspect>` elements from the `CKSetup.xml` (and the file when nothing is left in it), and
   the `EnsureAspect` code from the `Program.cs` (it becomes `return await CKomposableAppBuilder.RunAsync();`).
2. The run time connection string is `"SqlServer:DefaultDatabaseConnectionString"` of the host's configuration (the
   section is written at the same root key: U15; an environment variable is
   `SqlServer__DefaultDatabaseConnectionString`); `SqlDefaultDatabase` takes it from the start values of
   `SqlServerConfiguration`. `AppIdentity:Local:SqlServer:...` is not read: remove it. Code of the App takes
   `SqlDefaultDatabase` (or `SqlServerConfiguration`) rather than reading the configuration.
3. A model package that configures what the Apps of an AppContext share declares a configurable real object (U15); its
   engine side is an engine attribute on it (U21). What an App configures is its singletons (U15).

**Behavior:**
- "SqlServer" applies as soon as an App references CK.SqlServer.Setup.Model (a real object has no activation:
  `"SqlServer": false` is an error); without `DefaultDatabaseConnectionString`, the build fails ("The "SqlServer" real
  object has no "DefaultDatabaseConnectionString" ..."); the build of a deployment can't set up the database (an error:
  leave the AppContext out of the deployment, U10). Tests that build their `EngineConfiguration`
  (`EnsureSqlServerConfigurationAspect`) are unchanged.
- An unknown key of the "SqlServer" section, an invalid value: the build fails.
- The engines that the models require (their `[RequiredEngine]`) must be referenced by the builder (or the test
  project): the missing ones are listed in one error before the run (they were a `TypeLoadException` deep in it).

**Check:** no `SetupableAspectConfiguration` nor `SqlSetupAspectConfiguration` in a builder; the hosts' `appsettings.json`
have a `"SqlServer"` section (unless its values are burnt: U18); `architecture.md` describes it in "The real objects".
CK-Ng-Admin, CK-Ng-User-UserProfile, CK-Ng-Zorro-Contrib, CK-Sample-AspNetAuth (Auth3) and CK-Sample-MultiBinPath (two
Apps, one database) are migrated this way.

## U18. The configuration levels and `"$LOCK"`

A configuration value has a level (`ConfigurationLevel`, CK.Abstractions, CK-Abstractions): `Compile`
(fixed by the build), `Init` (read when the application starts) or `Run` (changed while it runs). The level is a
capability of the code that reads the value: the engine inputs (the compile keys of the contributors) are `Compile`, the
sections that the code reads at start are `Init`. A property declares it with `[Compile]`, `[Init]` (the default, written
for clarity only) or `[Run]` (their base class is `ConfigurationLevelAttribute`) on a property of a configuration model
(U14): the capability of the code that reads it (`[Run]`: U19). A `[Compile]` value of a model is read by the build and
burnt (from NgApp's model, CK.TS.Angular):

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

**Detect:** an Opened remote template (`"MaxInstanceCount"` on an entry of `"AppIdentity:Remotes"`, or a remote that is an
Opened fleet) whose `"KeyManagement": { "AutoTrustKey" }` is not `"Never"`; an `IAppBuilderContributor` of your own that
reads a section of the hosts' configuration at start, or projects a value (`AppConfiguration.ProjectValue`).

**Do:**
1. To fix a value at build time, write a `"$LOCK"` in the object that holds it (in a builder's `ckonf.jsonc`, or in the
   central one: an AppContext's entry, or `Defaults:App` for every App). From CK-Sample-AspNetAuth (the central
   `ckonf.jsonc`, Auth3's database):

   ```jsonc
   "SqlServer": {
     "DefaultDatabaseConnectionString": "Server=.;Database=CKSampleAuth3;Integrated Security=True;TrustServerCertificate=true",
     "$LOCK": { "DefaultDatabaseConnectionString": "Compile" },
     // Each deployment has its database.
     "$PER_DEPLOYMENT": [ "DefaultDatabaseConnectionString" ]
   },
   ```

   The patterns are relative to the object that holds the `"$LOCK"`: the configuration's `:` paths, where a whole segment
   `*` is any member of an object and `[*]` any item of an array (`"AppIdentity:Remotes:*:Address": "Compile"`,
   `"HttpEndpoint:Kestrel:Endpoints:*:Certificate": "Compile"`). An index (`Urls:0`) is refused. A `"$LOCK"` in a party
   (`"Local"`, an entry of `"Remotes"`) locks its value; in a `"Defaults"`, it locks the value of every party below it
   (its own key, otherwise the nearest `"Defaults"`), at the path of each party.
2. An Opened remote template keeps `"AutoTrustKey": "Never"` (or nothing): its dynamic instances are trusted by an
   approval only.
3. A contributor of your own declares what it reads at start, so that a `"$LOCK"` can restrict it:
   `AppConfiguration.DeclareInitSection( path )`; its sections of a kind (the parties of the AppIdentity contributor):
   `AppConfiguration.DeclareSectionKinds( path, kinds, fallbacks )`, and the kinds it knows
   (`DeclareKnownSectionKinds`). The section of a configurable type is written at its root key in the hosts (U15): a
   `"$LOCK"` in it burns its values in each App that receives it. A package restricts the values of a kind of party with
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
  the generated map: `IStObjMap` is an `ICKomposableMap`, CK.Abstractions), and CK.AppHost adds it after the
  other configuration sources, before the resolution of a fleet's placeholders. A configured value that differs, or a value that a lock covers without being burnt, is ignored with a
  warning (the values are never logged). A literal pattern that matches no value burns its absence.
- **The `[Compile]` values of a model are burnt without a `"$LOCK"`** (the models of the party features of the root
  party and of the client features: `AppConfiguration.AddCompileValue`): the build reads them (the Compile view of the
  model: `ConfigurationModelReader.TryReadCompileView<T>`, its other values at their defaults, not validated), they are
  not in the host's `appsettings.json`, and the model gets them at run time from the generated code, as the other burnt
  values. A `[Compile]` secret is resolved by the build and its value is burnt in the binary (U20). At run time a `[Compile]` value is a key of the model like the others: a test without builder
  configures it (`AppIdentityConfiguration.Create( monitor, c => c["Local:PartyClient:App:NgApp:RequestPath"] = "/" )`: U22).
- The build fails on an invalid level or pattern, a locked value that no code declares (`"Logging"`, `"CK-Monitoring"`:
  their `[assembly: ConfigurationHostSection]`, U13, declares them for the tools, not for a `"$LOCK"`), a level above the
  capability of the code (`"Run"` on a value read at start). In the central
  `Defaults:App`, the lowest level of a pattern wins.
- KeyManagement's `AutoTrustKey` other than `Never` written on an Opened remote template fails the build (it was refused
  at run time only, which it still is); a value from a `"Defaults"` is replaced by `Never` (an info).
- A changed `"$LOCK"` changes the signature of the generated code: the engine runs again.

**Check:** the build succeeds; a locked value is not in the host's `appsettings.json` and is in its generated code
(the `_compiledConfiguration` of `CK.StObj.GeneratedRootContext` in `$StObjGen/G0.cs`). CK-Sample-AspNetAuth locks
Auth3's connection string this way.

## U19. The run properties and the dynamic configuration

A value that its code can change while the application runs is a **run property**: a `[Run]` property of a
configurable singleton or of a configurable real object (U15). The packages of the dynamic configuration
(CK-Cris-Abstractions, CK-Cris, CK-AppIdentity-Transport) initialize them and change them while the application runs.
It is new: nothing to migrate, but an application that wants to change a value without a restart uses it.
`CrisExecutionHost.ParallelRunnerCount` is one: it is now the `ParallelRunnerCount` of `CrisExecutionHostConfiguration`.

**Detect:** a singleton property that the application changes while it runs from its own code or a command of its own
(a count of workers, a timeout); `CrisExecutionHost.ParallelRunnerCount` set by code.

**Do:**
1. Declare the run property on the model (from CK.Cris.Executor, CK-Cris):

   ```csharp
   [ConfigurableSingleton( "CrisExecutionHost" )]
   public sealed class CrisExecutionHostConfiguration : IConfigurableSingletonAutoService
   {
       int _parallelRunnerCount = 1;

       [Run]
       public int ParallelRunnerCount
       {
           get => _parallelRunnerCount;
           set
           {
               Throw.CheckOutOfRangeArgument( value >= 1 && value <= 1000 );
               if( Interlocked.Exchange( ref _parallelRunnerCount, value ) != value )
               {
                   ParallelRunnerCountChanged?.Invoke( this );
               }
           }
       }

       public event Action<CrisExecutionHostConfiguration>? ParallelRunnerCountChanged;
   }
   ```

   The declaration is a contract: a public `set` (not an `init`), thread safe, that validates (it throws on an invalid
   value). The value is a basic one (a number, a boolean, a string, an enum, a `TimeSpan`, a `Guid`); a nested model is
   entered for its own run values (`"Section:Options:Delay"`), a model in a list or in a dictionary can't have one. The
   service that uses the value takes the model and listens to its changes (`CrisExecutionHost` takes
   `CrisExecutionHostConfiguration`).
2. In the App: reference **CK.Cris.DynamicConfiguration** (CK-Cris) and, in a CK-AppIdentity application,
   **CK.AppIdentity.DynamicConfiguration** (CK-AppIdentity-Transport: the changes are kept in the store of the root party);
   in its builder, **CK.Cris.DynamicConfiguration.Engine** (CK-Cris). The application that sends the commands references
   **CK.IO.DynamicConfiguration** (CK-Cris-Abstractions); a client application that sends them registers them
   (`[RegisterTypeScriptType<IConfigurePropertyCommand>]`, `IGetRunPropertiesQCommand`), as CK-Sample-AspNetAuth's
   Admin does.
3. Configure the initial value in the App's `ckonf.jsonc`, by the root key of the singleton (from CK-Sample-AspNetAuth,
   Auth3):

   ```jsonc
   "CrisExecutionHost": { "ParallelRunnerCount": 2 },
   ```

   It is written as is in the host's `appsettings.json`: the path of the run property is
   `"CrisExecutionHost:ParallelRunnerCount"`, in `ckonf.jsonc` and at run time. A `"$LOCK"` restricts it (U18, at the
   same path): to `Init`, it is initialized and not changed; to `Compile`, it is burnt.

**Behavior:**
- At start (the `DynamicConfigurationService` is an `IHostedService`), the initial value of each run property is resolved,
  then set once: a configured value that changed since a change was recorded wins (the latest decision), otherwise the
  recorded change, otherwise the configured value; without any of them, the property keeps its start value.
- `IConfigurePropertyCommand` (a party command at the Critical level, sent to a local party of the application, directly
  or through the hub of the System): `PropertyPath` ("CrisExecutionHost:ParallelRunnerCount"), `Value` and
  `CurrentValue` as texts (invariant culture). The current value is compared (the optimistic concurrency): a conflict
  fails and its message gives the actual value; an invalid value fails with the setter's message; a change made while
  impersonating is refused. A success is recorded ("DynamicConfiguration.json" in the `-Local` store of the root party).
- `IGetRunPropertiesQCommand` lists the run properties that can be changed (the restricted ones are not listed), with
  their type and their current value as a text.
- The accessors are generated (`RunPropertyDirectory`): no reflection at run time. A `[Run]` property that breaks the
  rules (an `init`, a nested model, a list, a secret, a nullable value type) is a build error.

**Check:** the build succeeds; `IGetRunPropertiesQCommand` lists the run properties; a change survives a restart.
CK-Sample-AspNetAuth changes Auth3's `ParallelRunnerCount` from the Admin this way.

## U20. The secrets

A secret (a client secret, a password, a connection string with credentials) is never written in a configuration file:
its place holds a **handle**, the name of the secret, that the host resolves when it starts (`ConfigurationSecret`,
CK.Abstractions). It is new: a plain value still works, but it is in the files.

**Detect:** a secret value in a `ckonf.jsonc` or an `appsettings.json` (`ClientSecret`, `Password`, a connection string
with `Password=`); secrets in the user-secrets of a host (`UserSecretsId` in its `.csproj`).

**Do:**
1. Replace the value by a handle in the `ckonf.jsonc` (from CK-Sample-AspNetAuth's README, a scheme of the "Oidc" option
   of the AuthCenter):

   ```jsonc
   "Google": {
     "Authority": "https://accounts.google.com",
     "ClientId": "...",
     "ClientSecret": { "$SECRET": "Google:ClientSecret" },
     "Scopes": "openid email"
   }
   ```

   `"$SECRET"` is the only key of its object, with its optional development default (below); a name is made of segments
   separated by `:` made of letters, digits, `_` and `-`. The connection strings of the "SqlServer" real object (U17)
   accept a handle too (`"DefaultDatabaseConnectionString": { "$SECRET": "Db" }`, and the `ConnectionString` of its
   `"Databases"`).

   A value that is a secret in production but known and risk-free in development (a public test secret, an
   Integrated Security connection string) keeps it as the **development default** of its handle, `"$DEV_DEFAULT"`: a
   fresh clone then runs without its `#Dev/Secrets.json`. From CK-Sample-AspNetAuth's `ckonf.jsonc`:

   ```jsonc
   "SqlServer": {
     "DefaultDatabaseConnectionString": {
       "$SECRET": "Auth3:Database",
       "$DEV_DEFAULT": "Server=.;Database=CKSampleAuth3;Integrated Security=True;TrustServerCertificate=true"
     },
     "$LOCK": { "DefaultDatabaseConnectionString": "Compile" },
     ...
   },
   ...
   "ClientSecret": { "$SECRET": "Duende:ClientSecret", "$DEV_DEFAULT": "secret" },
   ```

   It is in clear in a committed file: never a real secret. The configurator offers it as the fix of a secret written as
   a plain value ("Make it the secret ... with its value as development default").
2. Give the values, by name, as the configuration keys `Secrets:<Name>` of the host:
   - in development, in the `#Dev/Secrets.json` file at the root of the solution (`#Dev` is ignored by git), whose root is
     the content of the `Secrets` section, shared by the parties of the solution:

     ```json
     { "Google": { "ClientSecret": "..." } }
     ```

   - elsewhere, from any configuration source of the host: an environment variable (`Secrets__Google__ClientSecret`), a
     vault provider added by the `configure` action of `CKomposableAppHost.Build`.
3. A package that knows that a value is a secret declares it, so that a plain value is reported at build time: a secret
   is a property of type `ConfigurationSecretValue` (CK.Abstractions) of its model (U14), the type says it. From
   CK.AppIdentity.AuthCenter.Oidc's `OidcSchemeConfiguration`:

   ```csharp
   public required ConfigurationSecretValue ClientSecret { get; init; }
   ```

   At run time the handles are resolved: its `Value` is the secret. Read before the handles are resolved (the build
   reads the configuration files), it is a value or the name of the secret of its handle (`IsHandle`, `SecretName`). A
   contributor that reads its keys by hand declares them with `AppConfiguration.AddSecretKey( path )`. In the stack: the
   client secrets of the "Oidc" option (U39), the passwords of the "MailKit" senders, the connection strings of the
   "SqlServer" real object.
4. An engine that needs the value at build time (the setup of a development database) reads the whole model of its
   configurable real object with `GenContext.TryReadBuildConfiguration` (U21): the reading resolves its secrets.

**Behavior:**
- The handle is projected as is in the host's `appsettings.json`.
- **A secret of the Compile level** (a `"$LOCK"` to `Compile` on the value, a `[Compile]` secret of a model: U18) is
  resolved by the build and **its value is burnt in the binary**: whoever has the binary has the secret, changing it
  needs a build (a warning says so). Its handle is neither projected nor listed in the manifest of a deployment. The
  development build reads it from `#Dev/Secrets.json`; the build of a deployment from the folder named by the
  `CK_SECRETS_DIRECTORY` environment variable (a file per secret, `__` separating the segments of its name, as the host
  reads it: `ConfigurationSecret.TryReadDirectory`). A missing secret fails the build (a missing optional one leaves its
  path absent), so does a name with the placeholders of a fleet. A deployment that must not burn a secret removes the
  `"$LOCK"` in its overlay (`"$LOCK": null`): from CK-Sample-AspNetAuth's `Deployment/#Production/ckonf.jsonc`:

  ```jsonc
  "SqlServer": { "DefaultDatabaseConnectionString": { "$SECRET": "Auth3:Database" }, "$LOCK": null },
  ```
- The host (CK.AppHost) resolves every handle after the burnt values and the instance of a fleet, through a last
  configuration source: the code reads the value at the path of the handle. A missing secret fails the start, with all
  the missing names at once; a value is never logged.
- An optional handle, `{ "$SECRET?": "<Name>" }`, names a secret that may be missing: its path is then absent (as if
  nothing were configured there), the missing optional names are logged. The deployment chooses it (a one-time
  enlistment ticket, U34; a feature activated by its secret); `ConfigurationSecret.IsHandlePath( path, out valuePath,
  out isOptional )` and `IsHandleKey` recognize both keys.
- **A development default** (`"$DEV_DEFAULT"`) has the lowest priority: any source that gives the secret wins
  (`#Dev/Secrets.json`, an environment variable, a folder of secrets, a vault). It is used where `#Dev/Secrets.json` is
  read only: the development build (a secret of the Compile level burns it, with an information line; the build-time
  reading of a real object, U21) and the development host (Development environment and a solution folder: the names
  given by their default are logged). A deployment never uses it: the secret stays required and listed in its manifest,
  the build of a deployment removes it from the `appsettings.json` it writes (the merge patch of an overlay keeps it
  otherwise), and a value per deployment is written by writing the handle only. In the overlay of a deployment, a
  `"$DEV_DEFAULT"` is a warning of the configurator (it is never used).
- At build time, an invalid handle is an error (a `"$DEV_DEFAULT"` is a value beside a `"$SECRET"` or `"$SECRET?"`); a
  plain value where a secret is declared is an information line (the development configuration accepts it).
- The legacy SQL setup still writes the connection strings it uses in the generated code and its logs.

**Check:** the build succeeds; the hosts' `appsettings.json` hold the handles; the host starts with the values in
`#Dev/Secrets.json` and fails with the list of the missing names without them (a handle with a development default
starts with its default).

## U21. `GenContext.TryReadBuildConfiguration`: the whole model of a real object at build time

An engine that acts on the external world at build time (the setup of a database) reads the **whole model** of its
configurable real object (U15), with the values of the build: `GenContext.TryReadBuildConfiguration<T>( monitor, out model )`
(CK.Engine.Core, CK-Engine). It is never a source of generated code (that is
`TryReadConfiguration`, the Compile view). The model is validated and its secrets are resolved by the reading:
- a burnt value (a `[Compile]` secret, or a value locked to `Compile` by a `"$LOCK"`) is the one that the builder burnt
  (already resolved: `#Dev/Secrets.json`, or the `CK_SECRETS_DIRECTORY` of the build of a deployment, U20);
- a secret that is not burnt comes from the development secrets in a development build, or from the development
  default of its handle (`"$DEV_DEFAULT"`, U20) when they don't have it; in the build of a deployment it is an error
  (its value belongs to the deployed host). A missing optional secret (`"$SECRET?"`) without development default leaves
  its value absent; a name with the placeholders of a fleet is an error.

`GenContext.IsDeploymentBuild` says whether the run is the build of a deployment. The engine run receives them:
`CKEngine.RunAsync( this EngineConfiguration configuration, IActivityMonitor monitor, AssemblyCache.Result? assemblies =
null, IConfiguration? appContextConfiguration = null, IReadOnlyDictionary<string, string>? developmentSecrets = null, bool
isDeploymentBuild = false )` (CK.Engine, CK-StObj), and the `GenContext` constructor (same new parameters). The App
builder gives them (`#Dev/Secrets.json`, its deployment). It is new: nothing to migrate.

**Detect:** an engine that needs a configured value or a secret at build time (a database setup configured in a
`CKSetup.xml`); a test of an engine that configures a real object with a secret.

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
       if( !gen.TryReadBuildConfiguration<SqlServerConfiguration>( monitor, out var configuration ) ) return;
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

   The action takes the `LegacyEngineConfiguration` to add a legacy aspect before the legacy engine creates them (U5).
2. A test gives the configuration of the AppContext and the development secrets to the run (from CK-Database's
   `SqlServerConfigurationTests`):

   ```csharp
   var secrets = new Dictionary<string, string> { { "Test:Db", TestHelper.GetConnectionString() } };
   var r = await configuration.RunAsync( TestHelper.Monitor,
                                         appContextConfiguration: Ckonf( """{ "DefaultDatabaseConnectionString": { "$SECRET": "Test:Db" }, "IgnoreMissingDependencyIsError": true }""" ),
                                         developmentSecrets: secrets );
   ```

   (`Ckonf` wraps its argument: `{ "SqlServer": ..., "App": {} }`.) `isDeploymentBuild: true` runs it as the build of a
   deployment.

**Behavior:**
- A secret that the reading can't resolve fails the reading (false, the error logged): "... is the secret '...' that the
  build needs: its value is missing from "#Dev/Secrets.json" ...", or "... the build of a deployment never reads a secret
  (its value is given to the deployed host) unless it is burnt (a "$LOCK" to Compile).".
- The values of the model are the ones of the whole AppContext (the most specialized type of its Apps, U15), not the
  Compile view.

**Check:** the build of the development sets up the database with the secrets of `#Dev/Secrets.json`; a test of the
engine passes its secrets. CK-Database (`SqlServerEngineAttributeImpl`) uses it.

## U22. The "AppIdentity" section: keyed `Remotes` and `Tenants`, the configuration models of the parties

The configuration of an application's parties is the **`"AppIdentity"`** section (it was `"CK-AppIdentity"`): the
`AppIdentityConfiguration` configurable singleton (`[ConfigurableSingleton( "AppIdentity" )]`, U15), read once at
start by the generated code, at the root of the App's `ckonf.jsonc` and of the host's configuration. Its parts are
configuration models (U14): `LocalPartyConfiguration` (a `"Local"`), `RemotePartyConfiguration` (a remote),
`TenantConfiguration` (a tenant domain). The list `"Parties"` is replaced by two keyed sections: **`"Remotes"`** and
**`"Tenants"`**; the groups are gone. The configuration classes of CK.AppIdentity.Configuration are replaced (they are
in CK.AppIdentity.Abstractions, U1):

| Was (explo/cris-auth) | Is (explo/uc) |
|---|---|
| `ApplicationIdentityServiceConfiguration` | `AppIdentityConfiguration` |
| `ApplicationIdentityLocalConfiguration` | `LocalPartyConfiguration` |
| `RemotePartyConfiguration` | `RemotePartyConfiguration` (a model: the keys of a remote) |
| `TenantDomainPartyConfiguration` | `TenantConfiguration` |
| `ApplicationIdentityConfiguration`, `ApplicationIdentityPartyConfiguration` | gone |

**Detect:**
- A `"CK-AppIdentity"` section in a host's `appsettings.json`, its user-secrets, an environment variable
  (`CK-AppIdentity__Local__...`), a test configuration;
- `"Parties"` in it (an array), an item of `"Parties"` without `PartyName` nor `FullName` (a group);
- `ApplicationIdentityServiceConfiguration`, `ApplicationIdentityLocalConfiguration`, `TenantDomainPartyConfiguration`,
  `ApplicationIdentityPartyConfiguration`, `CreateEmpty`, `IParty.Configuration`, `IParty.ConfigurationPath`,
  `ILocalParty.LocalConfiguration`, `AddRemoteAsync`, `AddMultipleRemotesAsync`.

**Do:**
1. **Rename the section** `"CK-AppIdentity"` to `"AppIdentity"`, in the `ckonf.jsonc` (U7) and in every run time source:
   the user-secrets (`"AppIdentity:Local:..."`), the environment variables (`AppIdentity__Local__...`).
2. **Key the remotes and the tenant domains.** A remote of `"Parties"` (an item with an `Address`, or whose party name
   is not the last segment of its domain) is an entry of `"Remotes"`, keyed by its party name without `$`; its
   `PartyName` is its key unless it writes one, its domain and its environment are the ones of its level unless it
   writes them. A tenant domain (an item without `Address` whose `PartyName` is the last segment of its domain) is an
   entry of `"Tenants"`, keyed by its party name: its domain is `"{the domain of the application}/{key}"` unless it
   writes its `DomainName`; a tenant has `Local`, `Defaults` and `Remotes` (its `"Parties"` become its `"Remotes"`), no
   `Tenants`. A group (an item without `PartyName`) is flattened: its `"Parties"` become entries of the `"Remotes"` of
   its level, its `"Defaults"` move to the parties or to the `"Defaults"` of the level. From CK-Sample-AspNetAuth's
   generated `Front/Auth3.Front.Host/appsettings.json`:

   ```jsonc
   "AppIdentity": {
     "FullName": "Sample/Auth3/$Front/#Dev",
     "Local": {
       "HttpEndpoint": { "Urls": "http://localhost:5300" },
       ...
     },
     "Remotes": {
       "Auth3": {
         "AuthCenterRemote": true,
         "Address": "tcp:127.0.0.1:37300",
         "KeyManagement": { "AutoTrustKey": "Once" }
       }
     }
   }
   ```

   The root keys: `FullName` (or `DomainName`, `PartyName`, `EnvironmentName`), `Local`, `Defaults`, `Remotes`,
   `Tenants`, `StoreRootPath`, `TrashBinRetention`, `StrictConfigurationMode`. A template (`"InstanceCount"`,
   `"Instances"`, `"MaxInstanceCount"`) is an entry of `"Remotes"` or of `"Tenants"` (U33). The keys of a remote that
   start with `$` are refused.
3. **Move the identity keys out of the `"Defaults"`:** a value of one party (its names, its `Address`, its `PublicUrl`,
   the instance keys: `DefaultsMode.None`) can't come from a `"Defaults"` (an error). A `"Defaults"` is a bag
   that the parties below it pull, feature by feature, key by key: `"AppIdentity:Defaults"` applies to the root's
   `"Local"`, its remotes and its tenants, `"Remotes:Defaults"` to the remotes of its level only.
4. **Read the models in code** (CK.AppIdentity.Abstractions): `IApplicationIdentityService.Configuration` is the
   `AppIdentityConfiguration`, `ILocalParty.LocalConfiguration` the `LocalPartyConfiguration`,
   `IRemoteParty.Configuration` the `RemotePartyConfiguration`, `ITenantDomainParty.Configuration` the
   `TenantConfiguration`. `IParty.Configuration` (the raw section) and `IParty.ConfigurationPath` are gone: a feature
   reads its model (U14), never the section of its party.
5. **Create the service in a test** from the model: `ApplicationIdentityService( AppIdentityConfiguration, IServiceProvider )`
   (from CK-AppIdentity's `AtomicWriteAndLockTests`). Before:

   ```csharp
   var config = ApplicationIdentityServiceConfiguration.CreateEmpty( "Test", "AtomicAndLock" );
   return new ApplicationIdentityService( config, new ServiceCollection().BuildServiceProvider() );
   ```

   After:

   ```csharp
   var config = new AppIdentityConfiguration { FullName = "Test/$AtomicAndLock" };
   return new ApplicationIdentityService( config, new ServiceCollection().BuildServiceProvider() );
   ```

   `ApplicationIdentityServiceConfiguration.Create( monitor, c => ... )` becomes
   `AppIdentityConfiguration.Create( monitor, c => ... )` (the callback configures the `"AppIdentity"` section, read by
   reflection), with the keyed sections: `c["Parties:0:PartyName"] = "R1"` becomes `c["Remotes:R1:PartyName"] = "R1"`
   (or any key of the remote: `c["Remotes:R1:Address"] = "..."`). `DefaultStoreRootPath` and the constants
   (`DefaultRootDomainName`, `ExternalDomainName`, `DevFolderName`, `DefaultTrashBinRetention`) are on
   `AppIdentityConfiguration`. A test host registers the configured singleton with
   `builder.AddAppIdentityConfigurationForTests()` (CK.Testing.AppIdentity, without engine: the generated code does it
   in an application); `AppIdentityTestHelper.DevStoreRootPath` sets the development store of the tests.
6. **Add a dynamic remote** with a `"Remotes"` section of one remote, keyed by its party name (from CK-AppIdentity's
   `DomainTests`). Before:

   ```csharp
   (await s.AddRemoteAsync( TestHelper.Monitor, s => s["PartyName"] = "$P1" )).ShouldNotBeNull();
   ```

   After:

   ```csharp
   (await s.AddRemoteAsync( TestHelper.Monitor, s => s["P1:PartyName"] = "$P1" )).ShouldNotBeNull();
   ```

   `AddMultipleRemotesAsync` takes the same keyed section with several remotes.
7. **The test applications of CK.Testing.Engine.AppIdentity.Cris** configure the `"AppIdentity"` section:
   `RunningApplication.CreateAsync( monitor, isSender, withRemote, configuration, configureServices, types )` creates the
   application without its built-in remote (`withRemote: false`) when the configuration declares the remotes it needs
   (a remote cannot be removed from a configuration section).

**Behavior:**
- **The configuration is read once, strictly:** the keys that the models describe are read strictly (an unknown key is an
  error), the other keys of a party are its features (U23). An invalid configuration fails the start (and the build,
  U7).
- **The unread defaults are reported:** at the end of its start, the application reports the values of the
  `"Defaults"` that nobody read, once: a value that a party can't take from a `"Defaults"` is an error, an unknown
  feature or an unknown key of a feature is a warning (an error under `StrictConfigurationMode`: U31), a value that every
  party below overrides (or a feature that no party below has) is a warning.
- **The resolution:** `AppIdentityConfiguration` is what is written; the `ApplicationIdentityService` resolves it in its
  constructor (an invalid configuration throws): the names of the application (the defaults of the host: its application
  name and its environment), the names of the remotes and of the tenant domains, their full names and their unicity
  (case insensitive), the instances of the templates, the store and the strictness.
- The generated code initializes the `CoreApplicationIdentity` from the configured singleton
  (`AppIdentityHost.InitializeCoreIdentity`, called by `ICKomposableMap.ConfigureHost`: U1); nothing reads the section by
  hand.

**Check:** no `"CK-AppIdentity"` key nor `"Parties"` is left (configuration files, user-secrets, environment variables,
tests); the hosts start. Every repository that configures a party (CK-AppIdentity, CK-AppIdentity-Transport,
CK-AspNet, CK-Mailer, CK-UserManagement, the samples) is migrated this way.

## U23. The features are declared by their key (`AllowFeatures` and `DisallowFeatures` are gone)

A party declares a feature by its key: `true` or the feature's section declares it, `false` turns off a feature that is
allowed by default. The declarations are looked up in the party's own keys, then in the `"Defaults"` above it: the
nearest level wins.

**Detect:** `AllowFeatures` or `DisallowFeatures` in a `ckonf.jsonc`, an `appsettings.json` (a projection: regenerate it,
see U7) or a test configuration (`c["Local:AllowFeatures"]`, `c["Parties:0:AllowFeatures"]`,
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
   // After (the remotes are keyed: U22).
   "Local": { "HttpEndpoint": { "Urls": "http://localhost:5300" } },
   "Remotes": { "Auth3": { "AuthCenterRemote": true, "Address": "tcp:127.0.0.1:37300" } }
   ```

2. **In a test configuration**, a `true` that the test then completes with settings is a conflict (a configuration key
   can't have a value and children): `c["Local:AuthCenter"] = "true"` followed by
   `c["Local:AuthCenter:Password:CriticalLifetime"] = "00:05:00"` throws "Unable to set ... since 'Local:AuthCenter' above
   has value 'true'". Write only the settings (the section declares the feature), or clear the value first:
   `c["Local:AuthCenter"] = null;`.

**Behavior:**
- A key whose value is `true` or `false` and that names no feature of the application is reported: a warning, an error
  in `StrictConfigurationMode` (a typo could leave a feature allowed by default on). Every key of a party is now checked
  (U26).
- On a remote, the key of the Local side of an asymmetric feature ("AuthCenter") is an error, unless it is `false`: a
  remote declares "AuthCenterRemote". A local party can declare "XXXRemote" (the Remote side, for the remotes added
  later).
- The declarations follow whether the feature is opt-in or opt-out (U24): `false` turns an opt-out feature (or
  option) off; a redundant `true` (on an opt-out one) or `false` (on an opt-in one) is a warning. A client feature is
  always opt-in: a client has it only when it declares it.
- **The types drive:** a key that declares a feature, a client feature or an option of a feature's section (`true` or a
  section) must name a member of the type set of its party (of its local party for a remote) or of its client. The
  set of a local party is written with names only: its opt-out features that are not turned off, the opt-in features
  that it or one of its remotes declares, and their options (a remote that declares a feature that its local party
  turns off with `false` fails). A local party has no `"Types"` nor `"ExcludedTypes"` (a build error). A client without
  `"Types"` has all the types of its App: only a restricted client (with `"Types"`) can make it fail. It is a build error
  (the engine checks the projection of the party) and a start error; `false` is fine.
- Declaring a client (`Local:PartyClient:X`) declares the "PartyClient" feature.

**Check:** no `AllowFeatures` nor `DisallowFeatures` is left and the parties start without "names no feature" warnings.
CK-Sample-AspNetAuth, CK-AspNet, CK-AppIdentity-Transport and CK-Mailer are migrated this way.

## U24. The feature drivers declare their feature: `[PartyFeature]`

The name of a feature, whether it is opt-out and the side of an asymmetric feature are declared by an attribute on each
concrete driver and read by the engine (in the generated `PartyComponentDirectory`, CK.AppIdentity): the constructor
arguments of `ApplicationIdentityFeatureDriver` are gone. A feature driver, a client feature and an option are
**configurable types** (`IConfigurableTypeAttribute`, CK.Abstractions): the configuration names them (the key of their
section) and switches them; the name is explicit, it doesn't come from the type name. A party feature, an option of a
party feature and an option of a client feature are opt-in (a party, a feature or a client has them only when it
declares them: `true` or their section) or opt-out (there unless the configuration turns them off: `false`); a client
feature is always opt-in.

**Detect:** a concrete class that specializes `ApplicationIdentityFeatureDriver` or `ApplicationIdentityStaticFeatureDriver`
(directly or not: every concrete driver), a concrete class that specializes `ClientFeature` (U28); a call to
`base( s, ... )` with more than the service; `ClientFeature.GetFeatureName`; an interface that extends
`IPartyComponentAbstraction`; a test that builds a map with `Types.Add( typeof( ApplicationIdentityService ), ... )`
or that registers feature drivers by hand (`services.AddSingleton<XXXFeatureDriver>()`).

**Do:**

1. **Every concrete feature driver declares its feature:** `[PartyFeature( "Name" )]` or
   `[PartyFeature( "Name", OptOut = true )]` (CK.AppIdentity.Abstractions, namespace `CK.AppIdentity`; CK.AppIdentity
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

     Its feature has a configuration model: its driver specializes `ApplicationIdentityFeatureDriver<TModel>` (U14). A
     driver without model specializes `ApplicationIdentityFeatureDriver` (or `ApplicationIdentityStaticFeatureDriver`).
   - **An asymmetric feature** (`base( s, "AuthCenter" )`): the feature name and the side on each driver (from
     CK.AppIdentity.AuthCenter.Local and .Remote). The two sides are independent packages: neither references nor
     requires the other (an App that has both sides references both). The configuration name of the Remote side is the
     feature name followed by "Remote" ("AuthCenterRemote"), computed by the attribute; the two sides agree on `OptOut`:

     ```csharp
     [PartyFeature( AuthCenterFeature.Name, Side = FeatureSide.Local )]
     public sealed class LocalAuthCenterFeatureDriver : ApplicationIdentityFeatureDriver<AuthCenterConfiguration>

     [PartyFeature( AuthCenterFeature.Name, Side = FeatureSide.Remote )]
     public sealed class RemoteAuthCenterFeatureDriver : ApplicationIdentityFeatureDriver
     ```

     A driver common to the two sides is an abstract base class (it has no attribute); consider first a static helper
     that both sides call.
   - **A feature of the local parties only** (the root party and the tenant domains, never a remote) says it:
     `[PartyFeature( "HttpEndpoint", LocalOnly = true )]` (its key on a remote is an error unless it is `false`; a
     `"Defaults"` that declares it gives it to the local parties below it only).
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
     `services.AddPartyComponentOptions( optionTypes )` for the options (U27).

**Behavior:**
- A name is made of letters, digits and dots, starting with a letter (no `_`), and is unique in its scope: among the
  feature drivers (the keys of a party, the "XXXRemote" ones included) and among the client features (the keys of a
  client); a party feature and a client feature can have the same name. The engine reports a duplicate, a missing
  attribute, an attribute on a type that is not a concrete package.
- The two sides of an asymmetric feature agree on `OptOut`. `false` turns an opt-out type off; `true` on an opt-out type
  and `false` on an opt-in one are redundant (a warning at start). No component is always there. The opt-out features
  of the stack are "KeyManagement", "Transport", "CrisChannel", "PartyClient", "DevRunningStatus" and "MailSender"; its
  opt-out options are "CngKeyStore" and "StaticFiles" (their "on" is the safe state); the other ones are opt-in (U39).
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

## U25. The description of a party is intrinsic

The description of a party (its public URL, its client applications...) is computed by the
`ApplicationIdentityService` itself, after the feature drivers have set the parties up: it is not a feature any more.

**Detect:** `PartyDescriptionFeatureDriver` (a test that lists it in its types or registers it); a `"PartyDescription"`
key in a configuration.

**Do:** remove them. A driver contributes to the descriptions as before (`ContributeDescription`,
`ContributeDerivedDescription`, `OnDescriptionChangedAsync`).

**Behavior:** every party is described; `PublicUrl` is a key of the local party (U26).

**Check:** no `PartyDescriptionFeatureDriver` is left. CK-AspNet and CK-AppIdentity-Transport are migrated this way.

## U26. The keys of a party are a closed set

The keys of a party are its own keys or features (`true`, `false` or the feature's section). The settings of a feature
are in its section, and what a package adds to a feature is an option of the feature (U27), in its section too.

**Detect:** in a `ckonf.jsonc`, an `appsettings.json` (a projection: regenerate it) or a test configuration, the keys of the
table below directly in a `Local`, a remote (an entry of `"Remotes"`, it was `Parties[i]`) or a `"Defaults"`.

**Do:** move them.

| Before | After |
|---|---|
| `RecoveryPublicKey`, `OperationalKeyDays`, `MaxSignatureDays`, `KeyRotationDays`, `TrustAnchors` (a `Local`) | `"KeyManagement": { ... }` |
| `AutoTrustKey`, `MaxClockOffset` (a remote, a `"Defaults"`) | `"KeyManagement": { ... }` |
| `ListeningAddress`, `ListeningTypes`, `NegotiationTimeout`, `AlwaysListening`, `DisallowEviction` | `"Transport": { ... }` |
| `AuthCenterParty` (a `Local`: the anchored Authentication Center) | `"AuthCenterRemote": { "Anchored": true }` on the remote that is the Authentication Center (U39) |
| `CoreKeyStore:CngProvider`, `CoreKeyStore:AllowFallback`, `CoreKeyStore:MachineWide` (CK.AppIdentity.KeyManagement.Cng) | `"KeyManagement": { "CngKeyStore": { "Provider": "...", "AllowFallback": ..., "MachineWide": ... } }` |
| `PasswordLostTokenLifetime` (a `Local`, CK.UserProfile.UserPassword.Lost) | `"AuthCenter": { "PasswordLost": { "TokenLifetime": "02:00:00" } }` |

`RouteHosts` is gone (U35). From CK-Sample-AspNetAuth (Worker2 and Auth3):

```jsonc
// Before (Worker2).
"Local": { "AuthCenterParty": "Sample/Auth3/$Auth3/#Dev", "TrustAnchors": { "Sample/Auth3/$Auth3/#Dev": "#Dev" } },
"Parties": [ { "PartyName": "$Auth3", "Address": "tcp:127.0.0.1:37300" } ]
// After.
"Local": { "KeyManagement": { "TrustAnchors": { "Sample/Auth3/$Auth3/#Dev": "#Dev" } } },
"Remotes": { "Auth3": { "AuthCenterRemote": { "Anchored": true }, "Address": "tcp:127.0.0.1:37300" } }

// Before (Auth3).
"Defaults": { "ListeningAddress": [ "tcp:127.0.0.1:37300" ] },
"Parties": [ { "PartyName": "$Front", "AuthCenterRemote": true, "AutoTrustKey": "Once" } ]
// After.
"Defaults": { "Transport": { "ListeningAddress": { "tcp": "127.0.0.1:37300" } } },
"Remotes": { "Front": { "AuthCenterRemote": true, "KeyManagement": { "AutoTrustKey": "Once" } } }
```

In a test configuration: `c["Parties:0:AutoTrustKey"]` becomes `c["Remotes:<Name>:KeyManagement:AutoTrustKey"]`,
`c["Defaults:ListeningAddress:0"] = "tcp:127.0.0.1:37300"` becomes `c["Defaults:Transport:ListeningAddress:tcp"] = "127.0.0.1:37300"`
(`ListeningAddress` is keyed by transport type: U31).

**Behavior:**
- **The keys of a party:** in a `Local`, `PublicUrl`; on a remote, its identity (`FullName`, `DomainName`, `PartyName`,
  `EnvironmentName`), `Address` and the keys of a template (U33). `Assemblies` and `DefaultAssembly` moved into the
  "ObjectMixer" feature (U37). Any other key must be a feature: an unknown key is a warning, an error in
  `StrictConfigurationMode`.
- A section declares its feature (U23): `"Defaults": { "Transport": { ... } }` declares Transport for the parties below
  (KeyManagement and Transport are allowed by default anyway).
- A setting is looked up as before (the party's own section, then the nearest `"Defaults"`), at its new path. The local
  settings (`RecoveryPublicKey`...) are still read from the `Local` only: one of them in a `"Defaults"` is an error (U31).
- **A remote that has "AuthCenterRemote" must have "CrisChannel"** (in both modes, `"Anchored": true` too: what is asked
  to the Authentication Center is sent on the channel of this link). "CrisChannel" is on by default: remove a
  `"CrisChannel": false` from this remote (a `"Defaults"` that turns it off needs a `"CrisChannel": true` on it).
  Otherwise the build and the start fail: "'RemoteAuthCenterFeatureDriver' of ... requires 'CrisChannelFeatureDriver'".
  A test that lists the types adds `typeof( CrisChannelFeatureDriver )`, `typeof( AnchoredKeyDirectory )` and
  `typeof( PartyRoutedCommandSender )` (CK.AppIdentity.Cris) to `typeof( RemoteAuthCenterFeatureDriver )`.
- **CngKeyStore** is an option of KeyManagement, enabled by default when CK.AppIdentity.KeyManagement.Cng is referenced
  (as before): `"KeyManagement": { "CngKeyStore": false }` puts the keys of a party in files. Its model is read key by
  key along the `"Defaults"` (U14). An invalid value (an unknown key, a value that is not a boolean) fails the setup
  instead of a warning. `CngCoreKeyStore`'s constructor is
  `( DefaultCoreKeyStore fallback, IServiceProvider? services )`.
- **PasswordLost** is an option of the AuthCenter (CK.UserProfile.UserPassword.Lost now references
  CK.AppIdentity.AuthCenter.Local), opt-in (U39): `"AuthCenter": { "PasswordLost": true }` (or its section) turns the
  lost password flow on; without it, the flow is off (no recovery mail, the anonymous command answers the same; a
  recovery link is refused). An
  application that is not an Authentication Center has no lost password flow. `PasswordLostTokenService.FallbackLifetime`
  is `PasswordLostOption.DefaultTokenLifetime`, and the service has `Option` and `IsEnabled`. It exists only with the
  "Password" option of the AuthCenter and the "MailSender" feature of the party (`[Requires<AuthCenterPasswordOption>]`,
  `[Requires<MailSenderFeatureDriver>]`): declared without them, it is an
  error. "UserInvitation" (CK.UserManagement.UserInvitation, opt-in too) requires "MailSender".

**Check:** the parties start without "unknown key" warnings. CK-Sample-AspNetAuth, CK-Ng-Admin, CK-Ng-User-UserProfile and
the tests of CK-AppIdentity-Transport are migrated this way.

## U27. An option declares its name and takes its model

An option (`IPartyComponentOption<TOwner>`: an option of a feature driver or of a client feature) declares its name and
whether it is opt-out, receives its configuration model in its constructor (or nothing), and its owner holds it.

**Detect:** `[FeatureOption]` or `[PartyClientOption]`; an override of `HttpEndpointOption.Initialize`, `HostingClientOption.Initialize` or
`ClientFeature.InitializeOptions`; a call to `PartyComponentOptionInfo.Create( services )`; an owner that selects its
options itself (`PartyComponentOptionDirectory.TrySelect` followed by `Create`).

**Do:**

1. **The attribute names the option:** `[FeatureOption]` becomes `[PartyFeatureOption( "Name" )]`
   (CK.AppIdentity.Abstractions, namespace `CK.AppIdentity`), `[PartyClientOption]` becomes
   `[PartyClientFeatureOption( "Name" )]` (same package and namespace). Keep the former name, the type name without its
   "Option" suffix. An option is opt-in; `OptOut = true` is for an option whose "on" is the safe state ("CngKeyStore",
   "StaticFiles"): an option that had `IsEnabledByDefault = true` for another reason becomes opt-in and its
   configurations list it (U39). From CK.UserProfile.UserPassword.Lost:

   ```csharp
   [PartyFeatureOption( "PasswordLost" )]
   public sealed class PasswordLostOption : IPartyComponentOption<LocalAuthCenterFeatureDriver>
   ```

   `PartyComponentOptionInfo.IsEnabledByDefault` is its `OptOut`.
2. **The option's constructor takes its model** (U14): a parameter whose type is a configuration model, read and
   validated for it key by key along the `"Defaults"` (its defaults when the option is enabled by `true` or by default);
   the other parameters are services, as before. An option without configuration has no model parameter (a key under it
   is an unknown key); an `IConfiguration` parameter is an error. What the option checked by hand is the `Validate` of its
   model. From CK.AppIdentity.HttpEndpoint (CK-AspNet):

   ```csharp
   [PartyFeatureOption( "ForwardedHeaders" )]
   public sealed class ForwardedHeadersOption : HttpEndpointOption
   {
       public ForwardedHeadersOption( ForwardedHeadersOptionConfiguration configuration )
       {
           var options = new ForwardedHeadersOptions { ForwardedHeaders = configuration.EffectiveHeaders };
           // Nothing is trusted by default: the configured proxies replace the loopback.
           options.KnownProxies.Clear();
           options.KnownIPNetworks.Clear();
           foreach( var p in ForwardedHeadersOptionConfiguration.Split( configuration.KnownProxies ) ) options.KnownProxies.Add( IPAddress.Parse( p ) );
           ...
   ```

   ```csharp
   public sealed class ForwardedHeadersOptionConfiguration : IConfigurationModel
   {
       public IReadOnlyList<string>? KnownProxies { get; init; }

       public IReadOnlyList<string>? KnownNetworks { get; init; }

       public string? Headers { get; init; }

       public int? ForwardLimit { get; init; }

       public void Validate( IConfigurationValidationContext context )
       {
           ...
               context.Error( $"'{context.Path}:KnownProxies': '{p}' is not an IP address." );
   ```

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
- The option of a feature driver is declared in the feature's section of the party or in a `"Defaults"` above it (the
  nearest declaration wins), its model is read key by key along them (U14).
- An option whose model is invalid (or whose constructor throws) fails the setup of the party (an option of a feature
  driver) or makes the client an error (an option of a client feature): a warning outside `StrictConfigurationMode`
  (U31).
- The name of an option is unique among the options of its owner.
- **An option can require a configurable type of its level or above** (`[Requires<T>]`, not optional): a party feature
  for an option of a feature driver or of a client feature (`[Requires<MailSenderFeatureDriver>]`), or an option of a
  party feature (`[Requires<InProcessHttpEndpointOption>]`). Outside the options of its owner, the requirement doesn't order it but means "only with it", as
  between options: an opt-out option that is not declared is disabled without it (an information is logged), an option
  enabled explicitly is an error, at run time and at build time. The engine
  refuses any other required type (an option of a client feature can also require a feature of its client, or an option of
  one) and the cycles.
- The engine refuses an `IConfiguration` parameter (or a derived configuration type) and more than one model
  parameter.

**Check:** no `[FeatureOption]`, `[PartyClientOption]`, `Initialize` nor `InitializeOptions` override, no option that
takes an `IConfiguration` is left and the engine runs. CK-AspNet (`ForwardedHeadersOption`),
CK-TS-AspNet (`StaticFilesOption`), CK-AppIdentity-Transport (`CngKeyStoreOption`) and CK-Ng-User-UserProfile
(`PasswordLostOption`) are migrated this way.

## U28. The client features

A client of a party is a bag of client features, as a party is a bag of features: what it is comes from its features,
not from its type. The configuration side is in U7 (step 2); this item is about the code.

**Detect:** a use of `IPartyClientFactory`, of a class that specializes `PartyClient`, of `PartyClient.Options` or
`PartyClient.InitializeOptions`, of `TypeScriptClient`, `TypeScriptClientFactory` or `TypeScriptClientOption`, of
`ClientInfo` or `ClientDirectory`, of `TypeScriptBinPathAspectConfiguration.UseDist`, or of the `Kind` of the `Clients`
section of a `DevRunningStatus.json`.

**Do:**

1. **A kind of client becomes a client feature:** a class that specializes `ClientFeature` (CK.AppIdentity.PartyClient)
   and declares its name (the key of its section in the client) with `[PartyClientFeature( "XXX" )]` (see U24: a client
   feature is always opt-in), and its driver, a `ClientFeatureDriver<XXXClientFeature>` that creates it
   (`Create( monitor, client )`), or a `ClientFeatureDriver<XXXClientFeature, TModel>` when the feature has a
   configuration model (`Create( monitor, client, model )`: U14), instead of an `IPartyClientFactory`. A client feature
   never reads a raw section. Its requirements are
   `[Requires<T>]` on the class: a feature of the party (`[Requires<HttpEndpointFeatureDriver>]`, instead of
   `RequiredFeatures`) or an abstraction implemented by another feature of the client (an interface that extends
   `IPartyComponentAbstraction`, `IWebAppBuild` for instance). Its description: override
   `ClientFeature.ContributeDescription( builder )` (`builder.RequestPath`, `builder.AddFacts`) instead of
   `PartyClient.Description`.
2. **`PartyClient` is a container:** read a client's features with `PartyClient.Features` or `GetFeature<T>()` (a
   feature type or an abstraction): `client.GetFeature<HostingClientFeature>()` instead of a cast to `TypeScriptClient`.
3. **The options of a client are the options of a client feature:** an option is an `IPartyComponentOption<TFeature>`
   (`[PartyClientFeatureOption]`, see U27), selected from the section of the feature and created with it: `ClientFeature.Options`,
   `ClientFeature.GetOption<T>()`. An option takes its model in its constructor (U27). `TypeScriptClientOption`
   becomes `HostingClientOption`, and `StaticFilesOption` is an option of the "Hosting" feature.
4. **`TypeScriptClient` becomes three features:** `TypeScriptClientFeature` (CK.TypeScript, "TypeScript": `ProjectPath`,
   `Facts`, see U29), `NgAppClientFeature` (CK.TS.Angular, "NgApp": the web build `IWebAppBuild`, its
   `ProjectPath`, `OutputPath`, `RequestPath` and `DevServerPort`) and `HostingClientFeature` (CK.TS.AspNet.Clients,
   "Hosting": `RequestPath`, `DevServerPort`, `UseDist`, `StaticFiles`, `Build`; the name of the client is
   `Client.Name`, `ClientFeature.Name` is the feature's: "Hosting"). `ClientInfo` and the
   `ClientDirectory` are gone (U29): the request path and the dev server port of a client are its web build's
   (`IWebAppBuild.RequestPath`, `IWebAppBuild.DevServerPort`), its facts the "TypeScript" feature's. `UseDist` is the run
   time key `"Hosting:UseDist"` (Hosting's model, `HostingConfiguration`); `TypeScriptBinPathAspectConfiguration` is
   gone (U42).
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

## U29. The "TypeScript" client feature

The TypeScript of a client (its generated "ck-gen" folder) is the **"TypeScript" client feature**:
`TypeScriptClientFeature` (CK.TypeScript, namespace `CK.TypeScript`), its model `TypeScriptClientConfiguration` (same
namespace), all `[Compile]` (U18): the build reads it, the run time gets it from the generated code. A TypeScript
framework is a client feature that requires it: `"NgApp"` (CK.TS.Angular) keeps the web build of the client, its model
`NgAppConfiguration` (`[Compile]` `RequestPath` and `DevServerPort`). `ClientInfo` and `ClientDirectory` are gone: the
features of the client carry what the build computed.

**Detect:**
- In a `ckonf.jsonc` (or a test configuration): a client with `"NgApp"` and without `"TypeScript"`; a TypeScript key
  (`TargetProjectPath`, `DefaultTypeScriptVersion`, `IntegrationMode`, `InstallYarn`, `GitIgnoreCKGenFolder`,
  `AutoInstallJest`, `EnableTSProjectReferences`, `DefaultCulture`, `ActiveCultures`, `Barrels`) outside a
  `"TypeScript"` section; a client `"Types"` that lists
  `"CK.TS.Angular.NgAppClientFeature, CK.TS.Angular"` without `"CK.TypeScript.TypeScriptClientFeature, CK.TypeScript"`.
- In code: `ClientInfo`, `ClientDirectory`, `ITypeScriptFramework.Info`, `NgAppClientFeature.Info`,
  `HostingClientFeature.Info`; a test map that adds `typeof( ClientDirectory )`; a test that declares the clients of a
  party with `TypeScriptBinPathAspectConfiguration` (`EnsureAspect<TypeScriptBinPathAspectConfiguration>()`).

**Do:**
1. **Every TypeScript client declares `"TypeScript"`**, with the TypeScript keys of the client; `"NgApp"` keeps
   `"RequestPath"`, `"DevServerPort"` and its options (`"DesktopNgApp"`, U12). From CK-TypeScript's
   `CK.TypeScript.Engine/README.md`:

   ```jsonc
   "MiniApp": { "Types": [ "CK.Ng.Cris.AspNet.CrisAspNetPackage, CK.Ng.Cris.AspNet" ],
                "TypeScript": { "ActiveCultures": [ "en", "fr" ] },
                "NgApp": { "DevServerPort": 4201 },
                "Hosting": true }
   ```

   Without TypeScript keys: `"TypeScript": true`. From CK-Configurator's `ckonf.jsonc`:

   ```jsonc
   "PartyClient": {
     "App": {
       "NgApp": { "RequestPath": "/", "DevServerPort": 4500 },
       "Hosting": true
     }
   }
   ```

   A client that lists its types also lists the "TypeScript" feature (a key doesn't bring its type in a restricted set,
   U7): `"CK.TypeScript.TypeScriptClientFeature, CK.TypeScript"`. The builders' generated `ckonf.jsonc` and the
   deployments' `ckonf.merged.json` follow at the next build (commit them).
2. **The code that read a `ClientInfo`** reads the features of the client: its web build, `IWebAppBuild`
   (CK.AppIdentity.PartyClient: `ProjectPath`, `OutputPath`, `RequestPath`, `DevServerPort`, `GetDevServerStart`), its
   hosting, `HostingClientFeature` (`RequestPath`, `DevServerPort`, `UseDist`, `StaticFiles`, `Build`), its
   TypeScript, `TypeScriptClientFeature` (`ProjectPath`, `Facts`, `Model`). The client applications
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
   `typeof( TypeScriptClientFeatureDriver )` in its map (no `ClientDirectory`; a test that generates the TypeScript of a
   client declares it: U42) and configures what the build would burn. From CK-AppHost-Desktop's `DesktopNgAppTests`:

   ```csharp
   c[$"Local:PartyClient:{name}:TypeScript:ProjectPath"] = project.StartsWith( TestHelper.TestProjectFolder )
                                                               ? project.RemovePrefix( TestHelper.TestProjectFolder ).Path
                                                               : project.Path;
   c[$"Local:PartyClient:{name}:NgApp:RequestPath"] = name == "App" ? "/" : "/mini-app";
   c[$"Local:PartyClient:{name}:NgApp:DevServerPort"] = name == "App" ? "4200" : "4201";
   if( desktop.Contains( name ) ) c[$"Local:PartyClient:{name}:NgApp:DesktopNgApp:Title"] = $"The {name}";
   c[$"Local:PartyClient:{name}:Hosting"] = "true";
   ```

**Behavior:**
- **"TypeScript" is the build feature of a client:** the TypeScript engine makes each client that declares it a
  TypeScript target of its App (U42), a `TypeScriptTargetConfiguration` (CK.TypeScript.Engine: the model of the client,
  its `ConfigurationPath` is the path of its "TypeScript" section in the host's configuration,
  `AppIdentity:Local:PartyClient:{Name}:TypeScript`); the engine of "NgApp" (CK.TS.Angular.Engine) completes it from the
  model of "NgApp" (`RequestPath`, `DevServerPort`: the client is then a client application). A client that declares
  `"NgApp"` has the `"TypeScript"` that it requires (writing `false` is a build error). A client with two build features
  is a build error. The request path of "NgApp" starts with a `/`, is `/{kebab-name}` by default and is
  unique among the clients of an App.
- **The engine writes two values:** the `ProjectPath` of the client (its target project, relative to the host's project
  when it is under it) and its `Facts` (the union of the `[PartyClientFact]` of its selected TypeScript packages), burnt
  in the generated code by an engine handler of CK.TypeScript.Engine (`[TypeScriptClients]` on
  `TypeScriptClientFeatureDriver`). Configuring them in a `ckonf.jsonc` is a build error ("can't be configured: the
  engine computes it"). At run time, `TypeScriptClientFeature.ProjectPath` is `Clients/{Name}` when it is unknown, and
  the `Facts` are contributed to the description of the client.
- `ITypeScriptFramework` (CK.TypeScript) has no member: it is the `[IsSingle]` abstraction of the framework of a client.
  `NgAppClientFeature.ProjectPath` is the one of the "TypeScript" feature, its `OutputPath` is
  `dist/{project folder}/browser`.

**Check:** every TypeScript key is in a `"TypeScript"` section, every client with `"NgApp"` has `"TypeScript"`, no `ClientInfo`
nor `ClientDirectory` is left; the builders run and the `ck-gen` of the clients is unchanged. CK-Sample-AspNetAuth,
CK-Configurator, CK-TS-AspNet (`MapClientsTests`) and CK-AppHost-Desktop (`DesktopNgAppTests`) are migrated this way.

## U30. One HttpEndpoint per local party

A local party has one HTTP endpoint: one origin (its public URL), one pipeline. The named endpoints of
`Local:HttpEndpoint` are gone: its `Urls` (or its `Kestrel` section) and its options are directly in it. Several listening
addresses don't need several endpoints: `Urls` takes several (separated by `;`, or an array), a `Kestrel` section
several Kestrel endpoints.

**Detect:** a `"HttpEndpoint": { "<Name>": { ... } }` in a `ckonf.jsonc`, an `appsettings.json` or a test
configuration (a key `Local:HttpEndpoint:<Name>:Urls`, `Local:HttpEndpoint:<Name>:Kestrel`,
`Local:HttpEndpoint:<Name>:ForwardedHeaders`...); a call to `AddHttpEndpoint`; a use of `HttpEndpointFeatureDriver.Endpoints`,
`RunningHttpEndpoint.Name` or `AspNetServerTestHelperExtensions.EndpointName` (CK.Testing.AspNetServer, now
CK.Testing.Engine.HttpEndpoint: U1); a script that
reads the `Http` section of a `DevRunningStatus.json` as an array.

**Do:**

1. **Remove the endpoint level** of `Local:HttpEndpoint` (in the `ckonf.jsonc` of a builder: the `appsettings.json` of the
   host is regenerated, see U7):

   ```jsonc
   // Before.
   "HttpEndpoint": { "Main": { "Urls": "http://localhost:5300", "ForwardedHeaders": { "KnownProxies": "10.0.0.12" } } }
   // After.
   "HttpEndpoint": { "Urls": "http://localhost:5300", "ForwardedHeaders": { "KnownProxies": "10.0.0.12" } }
   ```

   The keys of a test configuration follow: `Local:HttpEndpoint:Main:Urls` becomes `Local:HttpEndpoint:Urls` (in the
   `"AppIdentity"` section: U22).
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
   CK.AppIdentity does.

**Behavior:**
- The section is read by its model, `HttpEndpointConfiguration` (U14: `Urls`, `Kestrel`, `DefaultEndpoint`; the `Urls`
  are a value per deployment, U9). A `Local:HttpEndpoint` without `Urls` nor `Kestrel` (unless an option provides its
  server: `"InProcess": true`, U12), or with both, fails the start of the party; a named child is an unknown key.
- The options of the endpoint (`ForwardedHeaders`, `InProcess`) are the party's: their messages name
  `Local:HttpEndpoint:<Option>`. An `HttpEndpointOption` (a package's option) takes its model (U27).
- "HttpEndpoint" is a feature of the local parties only (`LocalOnly`: U24); only the root party has an endpoint, as
  before.

**Check:** no `HttpEndpoint` section has a named child, no `AddHttpEndpoint` nor `Endpoints` is left, and the party
answers on its `Urls`. CK-Sample-AspNetAuth, CK-Sample-MultiBinPath and the samples of CK-Ng-Admin, CK-Ng-User-UserProfile,
CK-Ng-Zorro-Contrib and CK-Observable-Domain are migrated this way.

## U31. A section is read only through its owner's model

A configuration section has one owner, and it is read only through the owner's model: never by its keys, by the owner
or by another package. A component (a feature driver, a client feature, an option) has one model (U14): its `[Compile]`
values are the ones that the build reads (U18: they are burnt, the run time model gets them from the generated code),
the others are read when the party starts. **A component without model has no configuration of its own:** its keys are
its options. The type set of a client (`"Types"`, `"ExcludedTypes"`) is `TypeSetConfiguration`'s
(CK.Engine.Configuration); a party has no type set of its own (the App's `"Types"` are the App's: U7).

**Detect:**
- In a `ckonf.jsonc` (or a test configuration): a client's `"Hosting"` with `"RequestPath"` or `"DevServerPort"`; an
  entry of a client's `"Types"` that is an object (`{ "Name": "...", ... }`); a `"ListeningAddress"` that is
  a string or an array; a `"MetricsCsv"` or `"MetricsInfluxDb"` section; a KeyManagement local key (`TrustAnchors`,
  `EnlistTicket`, `RecoveryPublicKey`, `KeyRotationDays`, `OperationalKeyDays`, `MaxSignatureDays`, `KeyRingKey`,
  `KeyRingPreviousKey`) in a `"Defaults"`.
- In code: a feature driver or a client feature driver that reads keys of its section (`configuration["..."]`,
  `GetSection`, `TryResolveValue`... in its `Create` or its setup) instead of its model (U14); a driver that checks
  its keys (`PartyComponentOptionDirectory.IsOptionName`); `TypeScriptBinPathAspectConfiguration.ClientConfigurationKeys`; `CsvMetricsConsumerFeatureDriver`,
  `InfluxDbMetricsConsumerFeatureDriver`; `ITransportTypeService.ParseAddress( ..., ImmutableConfigurationSection )`,
  `TransportTypeAddress.Section`; `DesktopHostRunner.GetWindowSettings( IConfiguration )`.

**Do:**
1. **The request path and the dev server port of a client are its web build's:** they move from `"Hosting"` to
   `"NgApp"` (its model `NgAppConfiguration` of CK.TS.Angular, `[Compile]`: U29), `"Hosting"` keeps `"UseDist"` and its
   options (`true` without them). From CK-Sample-AspNetAuth's `ckonf.jsonc`:

   ```jsonc
   // Before.
   "App": { "NgApp": true, "Hosting": { "RequestPath": "/", "DevServerPort": 4200 } },
   // After.
   "App": { "NgApp": { "RequestPath": "/", "DevServerPort": 4200 }, "Hosting": true },
   ```

   The builders' generated `ckonf.jsonc` and the deployments' `ckonf.merged.json` follow at the next build (commit them).
2. **A type of `"Types"` is its name:** an object entry of a client becomes its name. The TypeScript settings of the
   type (`TypeName`, `Folder`, `FileName`, `SameFileAs`, `SameFolderAs`) are code: the `[TypeScriptType]` of the type
   (`[TypeScriptType( TypeName = "Thing" )]`); the configuration has none. A Poco type leaves the `"Types"` of the client
   (U46).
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
5. **A driver of your own that reads its section has a model** (an `IConfigurationModel` class, U14): the feature driver
   specializes `ApplicationIdentityFeatureDriver<TModel>` (`GetModel( party )`), the client feature takes it in its
   constructor (`ClientFeatureDriver<T, TModel>`), and it stops reading the section and checking its keys. A setting that
   was "on when its section exists" makes the feature opt-in. A setting that must be configured on
   each party (a security setting) is `[ConfigurationDefaults( DefaultsMode.None )]` on the property, or
   `[ConfigurationModel( Defaults = DefaultsMode.None )]` on the model when it is the case of most of its properties
   (CK.Abstractions). A model is always decorated with `[ConfigurationModel]`, empty when the "Defaults" complete it key by
   key.
6. **A value read by the build** is a `[Compile]` property of the model of its component (U18). An App builder
   contributor receives the Compile view of the model (its `[Compile]` values, the others at their defaults): of a party
   from the AppIdentity contributor (CK.AppIdentity.Engine),
   `AppIdentityAppBuilderContributor.GetPartyCompileView<TModel>( app, featureName )`; of a client from the PartyClient
   contributor (CK.AppIdentity.PartyClient.Engine, U1), `PartyClientAppBuilderContributor.DeclaredClient.GetCompileView<TModel>( featureName )`;
   `DeclaredClient.IsOptionEnabled( featureName, optionType )` says what the configuration enables. The
   `TypeScriptAppBuilderContributor` (CK.TypeScript.Engine, it takes the `PartyClientAppBuilderContributor`) reads the "TypeScript" feature of each client; a framework's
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
  `DefaultsMode.None` key in a `"Defaults"` and the errors of a model's `Validate` (a value out of its range) are
  errors in every environment. "PartyClient" has a model too: `PartyClientConfiguration` (CK.AppIdentity.PartyClient),
  its clients are its entries (`ClientConfiguration`: a type set and the client features as slots of kind "Client"),
  never in a `"Defaults"`.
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

## U32. No tenant domain is added from a free configuration at run time

A tenant domain is configured: it is an entry of `"Tenants"` (U22), in the `ckonf.jsonc` of the App or in the
configuration of a test. A tenant created at run time is an instance of an Opened tenant template (U33). Nothing creates
a tenant from a free configuration anymore: such a tenant would have nothing to be created again from at the next start.

**Detect:** `AddTenantDomainAsync`, `AddPartiesAsync` or `AddedDynamicParties` of `IApplicationIdentityService`
(CK.AppIdentity.Abstractions).

**Do:**
- A tenant added at run time becomes a configured one, in the configuration of the service (U22):

  ```csharp
  // Was: var acme = await service.AddTenantDomainAsync( monitor, c => { c["FullName"] = "Acme/$Acme"; c["Parties:0:PartyName"] = "AcmeBox"; } );
  c["Tenants:Acme:FullName"] = "Acme/$Acme";
  c["Tenants:Acme:Remotes:AcmeBox:Address"] = "...";
  // ...
  var acme = service.TenantDomains.Single();
  ```

  The configuration of a tenant has the keys `FullName` (or `DomainName`, `EnvironmentName`), `Local` and `Remotes`
  (from CK-AppIdentity's `PartyClientFeatureTests`: `c["Tenants:D1:FullName"] = "D1/$D1"; c["Tenants:D1:Local:Serving"] = "true";`).
- `AddPartiesAsync` that added remotes only becomes `AddMultipleRemotesAsync` on the root (an `ILocalParty`), or
  `AddRemoteAsync` for one remote, with a keyed `"Remotes"` section (U22). A remote can still be added at run time to a
  configured tenant domain (`tenant.AddRemoteAsync`) and destroyed (`IOwnedParty.DestroyAsync`).
- A test whose subject was the lifecycle of a dynamic tenant (destroying it, a static feature refused on it) is removed:
  CK.AppIdentity tests it with the tenant templates.

**Behavior:** `ITenantDomainParty` is still an `IOwnedParty`. `IsDynamic` is false for a configured tenant domain (it
can't be destroyed) and true for a run-time instance of an Opened tenant template (`IsDynamicInstance`): it is removed
by `RemoveTenantInstanceAsync` (U33).

**Check:** none of the three names is left. CK-AppIdentity-Transport (AuthCenter and transport tests) and CK-AspNet
(HttpEndpoint tests) are migrated this way.

## U33. The fleets and the templates of parties

A party described once can have several instances: a **template** is a section with `"InstanceCount": n` or
`"Instances": [ "Top", "Red" ]` (`ConfigurationTemplate`, CK.Configuration). Its values use the placeholders of an
instance: `{Index}` (1-based), `{Name}` (the item of `"Instances"`, or the index), `{n+Index}` (`"{5400+Index}"`), and,
in a template inside a fleet, the fleet's qualified by its App name (`{Trolley.Name}`): the innermost template wins. The
placeholders are in the values, never in the keys; a `{...}` that is none of these forms is left as is. It is new: nothing
to migrate, but a project that wants several identical parties uses it.

**Detect:** several builders, or several remotes or tenant domains (entries of `"Parties"` on explo/cris-auth), that
differ only by a name, a port or a path.

**Do:**
1. **A fleet is an App with instances** (from CK-Sample-AspNetAuth, its central `ckonf.jsonc`):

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
2. **In the central configuration, a remote names a fleet by its pattern** (U8): the remote `"Auth3"` of the fleet App
   is a remote of every instance; the remote `"Worker-{Name}"` of Auth3 is the fleet, a remote template (the fleet's
   `"InstanceCount"` or `"Instances"` copied in it: writing them is an error): one remote per instance, its values can
   use the placeholders (`"Address": "tcp:10.0.0.1:{37300+Index}"`).
3. **A template entry of `"Remotes"` or of `"Tenants"`** (with or without a central configuration) is a remote or a
   tenant domain per instance. Its key is the party name of its instances, with its placeholders:
   `"Tenants": { "Shop-{Name}": { "Instances": [ "Paris", "Lyon" ] } }` (`RemotePartyTemplate`, `TenantDomainTemplate`,
   CK.AppIdentity.Abstractions).
4. **Start an instance:** the host of a fleet needs `--Instance=<Name or index>` (the `"Instance"` configuration key);
   `#Dev/Start.ps1` starts every configured instance. A test that builds the host with `CKomposableAppHost.Build` passes it
   in its arguments (`CKomposableAppHost.Build( ["--Instance=2"], ... )`).
5. **An Opened fleet accepts dynamic instances** (from CK-Sample-AspNetAuth, its central `ckonf.jsonc`):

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
   (`dotnet run -- --Instance=3`). A remote that is the fleet receives its `"MaxInstanceCount"` (a remote template);
   without a central configuration, write it in the entry of `"Remotes"`.
6. **An Opened tenant template holds run-time tenant domains** (from CK-Sample-AspNetAuth, Worker2 in its central
   `ckonf.jsonc`):

   ```jsonc
   "Tenants": {
     "{Name}": { "DomainName": "Sample/Auth3/Customers/{Name}", "MaxInstanceCount": 5 }
   }
   ```

   An Opened tenant template is keyed `"{Name}"`, with a `"DomainName"` that ends with `/{Name}` (the default domain,
   `"{the domain of the application}/{Name}"`, does), never a `"FullName"`: its run-time tenants are named by their
   creator (`Acme` is `Sample/Auth3/Customers/Acme/$Acme`). In its inner templates, its placeholders are `{Tenant.Name}` and
   `{Tenant.Index}`; a party name inside it can't use `{Tenant.Index}`, and a tenant template can't contain another one.
   The application creates, moves and removes them (`IApplicationIdentityService.AddTenantInstanceAsync( monitor,
   template, "Acme" )`, `SetTenantIndexAsync`, `RemoveTenantInstanceAsync`; `TenantTemplates`, `UnloadedTenants`), or an
   operator does it on the tenants page (CK.Ng.AppIdentity.Tenants of CK-Ng-Admin on the page's App, CK.AppIdentity.Tenants
   of CK-AppIdentity-Transport on the page's App and on the App of the template; both Apps have the
   AuthCenter as a remote: the page's App needs no remote for the App of the template).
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

## U34. The pre-authorized enlistment ticket

An operator who expects a party (a deployed host, an instance of a fleet) opens an enlistment ticket for it; the party
starts with it and the Authentication Center trusts its key at once: no approval code, no pending approval. A deployed
party can't show an approval code to an operator, and its first start must anchor its center: the ticket does both (it
carries the anchor of the center, it replaces the anchors file of a deployment), and while it is open nobody else can
enlist under the expected name. It is new.

**Detect:** a deployment whose parties are approved with a code at their first start, or that ships a trust anchors file
(`"KeyManagement": { "TrustAnchors": ... }`) to anchor its Authentication Center.

**Do:**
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
3. In a deployment where no key is trusted on first use (`"AutoTrustKey": "Never"`), every party that has the
   Authentication Center as a remote takes a ticket this way, the party that hosts the approval page included. Its ticket comes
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

## U35. The routes are gone: a System is a star around its Authentication Center

The parties announce no routes any more. Every party that designates an Authentication Center has it as a
remote; a command for a party that is not a remote goes through the center (the hub, `IPartyRelay`): at most
[party, center, target]. What a route carried is a fact read where it is needed: the approval page is the client
application with the `"Enlistment"` fact (`[PartyClientFact( "Enlistment", ... )]`), the center reads it from the
descriptions of its remotes and states its URL (`EnlistmentUrlStatement`); the pending approvals and the instances are
asked through the hub (`[Internal] IGetHeldEnlistmentQCommand`), no more collected along a route.

The routes served an arbitrary topology (announced, computed and propagated by every party, authorized against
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
2. Link every party that designates an AuthCenter to it: the center must be one of its remotes, the one that declares
   `"AuthCenterRemote"` (`Local:AuthCenterParty` is gone: U26).
3. A driver that contributed to the second phase of the description contributes in `ContributeDescription` (the
   description has one phase: `PartyDescription.Builder.Build()`).
4. A routed command is sent along a path: `PartyRoutedCommandSender.SendToAsync( monitor, services, origin, command,
   destination )` (a direct remote, otherwise through the hub) or `SendAlongPathAsync`.

**Behavior:**
- A `RouteHosts` key is an unknown key of the "Transport" or "AuthCenter" model (U31: a warning in `#Dev`, an error
  elsewhere).
- Several approval pages among the remotes of the center: an error of the center (`SecurityCritical`), no page is stated.
- A holder accepts an approval countersigned by its AuthCenter (without AuthCenter: from itself or a direct remote that
  serves the approval page). The removal of an instance (`IRemoveHeldPartyInstanceCommand`) requires the operator at the
  Critical level: without AuthCenter, only a page served by the holder removes it.
- The descriptions, the initial message of the transport and the signed System list lose their route parts (the wire
  format changes: all the parties of a System use the same version).

**Check:** the sample: the Admin is the approval page without configuration; a Worker waiting on Auth3 is approved from
the Admin through Auth3. The references are CK-AppIdentity-Transport's `EnlistmentPageTests` and `EnlistmentTests`.

## U36. The DataProtection key ring is in the store of the party

The DataProtection key ring of a process (it protects the identity key files, the encryption keys of
the parties and what ASP.NET protects) is in the private store of the root party, `-Local/DataProtection-Keys`, no more
in the folder of the account (`%LOCALAPPDATA%\ASP.NET\DataProtection-Keys`, `~/.aspnet/DataProtection-Keys`). Its
encryption at rest: the secret `Local:KeyManagement:KeyRingKey` of the root party, otherwise the CNG store
(CK.AppIdentity.KeyManagement.Cng: the TPM), otherwise DPAPI on Windows, otherwise none (a warning outside `#Dev`).

The folder of the account is shared by all its applications, unencrypted on Linux, and absent when the account
has no profile (a container, a service account): ASP.NET then keeps the ring in memory and a restart loses the identity
of the party. The store of the party is where its identity is.

**Detect:** a `#Dev/Store` (or a deployed store) created before this version: its key files were protected by the ring of
the account. A host that calls `PersistKeysTo...` or `ProtectKeysWith...` keeps its choice (nothing to detect).

**Do:**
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

## U37. The "ObjectMixer" feature: its model, its assemblies, opt-in

The mixers of a party are the opt-in **"ObjectMixer"** feature (`[PartyFeature( "ObjectMixer" )]`, CK.Object.Mixer,
CK-Object-Mixer), read by its model `ObjectMixerFeatureConfiguration` (U14). The raw `"ObjectMixers"` key is gone and so
are the `"Assemblies"` and `"DefaultAssembly"` keys of a party: the assemblies where the `"Type"` of the mixers are
resolved are a part of the feature, `"ObjectMixer:Assemblies"`. `ApplicationIdentityConfiguration.AssemblyConfiguration`
is gone with its class (U22).

**Detect:** an `"ObjectMixers"` key, or an `"Assemblies"` or `"DefaultAssembly"` key, in a party (its `"Local"`, a
remote, a tenant domain) or in a `"Defaults"`; `AssemblyConfiguration` read from a party's configuration.

**Do:**
1. **Move the mixers and their assemblies into `"ObjectMixer"`**: the mixers are its `"Mixers"`; the assemblies are its
   `"Assemblies"`, with `"Default"` (was `"DefaultAssembly"`) and `"Aliases"` (was the `"Assemblies"` dictionary: each
   assembly name to its alias). From CK-Object-Mixer's `SimpleTests`. Before:

   ```jsonc
   "Local": {
     "Assemblies": { "CK.Object.Mixer.Tests": "T" },
     "ObjectMixers": {
       "Number": { "Type": "ObjectMixer", "Processor": { "Type": "NegateDouble, T" } }
     }
   }
   ```

   After:

   ```jsonc
   "Local": {
     "ObjectMixer": {
       "Assemblies": { "Aliases": { "CK.Object.Mixer.Tests": "T" } },
       "Mixers": {
         "Number": { "Type": "ObjectMixer", "Processor": { "Type": "NegateDouble, T" } }
       }
     }
   }
   ```

2. **Lock the assemblies with `"SealedSection": true`** (U14), not with `"Assemblies": { "IsLocked": true }`: a
   `"Defaults"` that seals them forbids any party below it to change them (from the same tests):

   ```jsonc
   "Defaults": {
     "ObjectMixer": { "Assemblies": { "Aliases": { "CK.Object.Mixer.Tests": "T" }, "SealedSection": true } }
   },
   "Local": {
     "ObjectMixer": { "Mixers": { "For strings...": { "Type": "StupidString, T" } } }
   }
   ```

3. **Code that builds an `AssemblyConfiguration`** for its own polymorphic configuration reads it in its model and calls
   `AssemblyConfiguration.Create( monitor, defaultAssembly, aliases )` (CK.Configuration): the values are read along the
   levels by the model (the nearest level wins, entry by entry). From `ObjectMixerFeatureDriver`:

   ```csharp
   var assemblies = AssemblyConfiguration.Create( context.Monitor, model.Assemblies?.Default, model.Assemblies?.Aliases );
   if( assemblies == null ) return false;
   var builder = new TypedConfigurationBuilder( assemblies );
   ```

**Behavior:**
- **Opt-in** (it was allowed by default): a party has mixers when its `"ObjectMixer"` section has `"Mixers"`; empty
  `"Mixers"` is a warning. The
  `"Mixers"` are an opaque section of the model: the build can't describe their types (they come from plugin
  assemblies), the feature reads them at start.
- An `"ObjectMixers"`, `"Assemblies"` or `"DefaultAssembly"` key of a party is an unknown key (U26: a warning, an error
  under `StrictConfigurationMode`). An alias used by two assemblies, or that contains a comma: the start fails.

**Check:** no `"ObjectMixers"`, no party-level `"Assemblies"` nor `"DefaultAssembly"`; the mixers are found
(`ObjectMixerFactory.Create<T>( party )`). CK-Object-Mixer is migrated this way.

## U38. The mail features: "MailSender", "MailRelay" and "MailBranding"

How a party sends its mails is the **"MailSender"** feature of CK.Mailer (it was "EmailSender"): each local party (the
root and its tenant domains) has its own **named** senders, grouped by kind (an option of the feature: "MailKit", from
CK.Mailer.MailKit; it was "Smtp"). The party that sends the mails of other parties is the **"MailRelay"** feature (it was
"MailSender"): CK.AppIdentity.MailRelay.Local, CK.AppIdentity.MailRelay.Remote and CK.IO.MailRelay (CK-Mailer, the
`explo/uc` version line of CK.Mailer) replace CK.AppIdentity.MailSender.Local, .Remote and CK.IO.MailSender.

**Detect:** a `"MailSender"` or `"MailSenderRemote"` key (the relay); an `"EmailSender"` key; a reference to
CK.AppIdentity.MailSender.Local, CK.AppIdentity.MailSender.Remote or CK.IO.MailSender; `EmailSenderFeatureDriver`,
`IEmailSenderFactory`, `EmailSenderFactory`, `SmtpEmailSenderFactory`, `RemoteMailSender`, `MailSenderHandler`,
`LocalMailSenderFeatureDriver`, `RemoteMailSenderFeatureDriver`, `DefaultEmailSenderRegistration`; an implementation of
`IMailBrandingProvider` (CK.Mail.SharedLayout, CK-UserManagement).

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
   (`MailSenderOption.ReadNamedSenders`, see U27).
5. **The code that sends mails:** `IDefaultEmailSender` is unchanged (the default sender of the root party): it is an
   auto service implemented by `DefaultEmailSender` (CK.Mailer; the real object `DefaultEmailSenderRegistration` is
   gone; without generated code, `DefaultEmailSender.AddDefaultEmailSender( services )` registers it). The senders of
   another local party: `party.GetMailSender( name )` (`MailSenderExtensions`, the default one when `name` is null) or its
   `MailSenders` feature.
6. **PasswordLost** (CK.UserProfile.UserPassword.Lost) accepts `"AuthCenter": { "PasswordLost": { "Sender": "..." } }`,
   **UserInvitation** (CK.UserManagement.UserInvitation, which now references CK.AppIdentity.AuthCenter.Local) is the
   "UserInvitation" option of the AuthCenter (always enabled: `"UserInvitation": false` is an error) and accepts
   `"AuthCenter": { "UserInvitation": { "Sender": "..." } }`;
   `PasswordLostMailer` and `UserManagementMailer` (CK.UserManagement.UserInvitation) no longer take an
   `IDefaultEmailSender` in their constructor (a specialization drops it): they send with the senders of their local party.
7. **The branding of the mails** is the opt-in, local only "MailBranding" feature (`[PartyFeature( "MailBranding",
   LocalOnly = true )]`, CK.Mail.SharedLayout), read by its model `MailBrandingConfiguration` (its keys don't change:
   `LogoUrl`, `BrandName`, `PrimaryColor`, `PrimaryColorHover`, `HeaderBackgroundColor`, `FooterAddress`, `FooterPhone`,
   `FooterEmail`). The section stays `"Local": { "MailBranding": { ... } }`; a `"Defaults"` can give the same branding to
   every local party below it. A provider of its own (`[ReplaceAutoService]`) implements
   `IMailBranding GetBranding( ILocalParty party )` (it was `GetBranding()`): the party is the current local party of the
   mailer. `DefaultMailBrandingProvider` takes the `MailBrandingFeatureDriver` (it took the `IApplicationIdentityService`
   and read the section by hand).

**Behavior:**
- A mail goes through **one** sender (several senders used to send each mail several times).
- The senders of a tenant domain are its own (they all went to the root).
- With several senders and no `"Default"`, an unknown `"Default"`, an unknown key of a MailKit sender or an invalid
  value: the start of the application fails. A remote that declares `"MailSender"` is a start error.
- A missing sender (an unknown name, a relay not connected yet, a party without "MailSender") fails the sending of the
  mail (the `SendResponse.ErrorMessages` say why), it doesn't throw.
- A relay sends with the sender that the caller names (`"MailRelayRemote": { "Sender" }` on its remote), else its
  `"MailRelay": { "Sender" }`, else its default; it never relays to another relay.
- The branding of a tenant domain is its own (the root's branding applied to all the mails): a tenant overrides it in its
  `"Local"`. A `"MailBranding"` on a remote is an error (LocalOnly: U24).

**Check:** no `"EmailSender"`, `"MailSenderRemote"` nor `"Smtp"` key is left, no `"MailSender": true` (it is
`"MailRelay"`), and the application starts. CK-Ng-User-UserProfile, CK-Ng-Admin and CK-Sample-AspNetAuth (their
samples, the PasswordLost tests) are migrated this way.

## U39. The scheme families and the other options of the AuthCenter are opt-in options

A scheme family of the AuthCenter (OpenID Connect, passkeys, the password and the weak logins) is an option of the
`LocalAuthCenterFeatureDriver` (CK.AppIdentity.AuthCenter.Local, CK-AppIdentity-Transport): its section is the
sub-section of its name (`"AuthCenter:Oidc"`, `"AuthCenter:Passkey"`), read by its model (U27), and the AuthCenter
creates the family of each local Authentication Center. **A scheme is available only through an enabled family and its
registered login provider:** the "Basic" scheme needs the "Password" option (CK.AppIdentity.AuthCenter.Password), the
"Weak" scheme the "Weak" option (CK.AppIdentity.AuthCenter.Weak). An option holds the family only, never the provider
(the provider is the backend's: CK.DB.User.UserPassword, CK.DB.Actor.WeakActor...).

**The options of the AuthCenter are opt-in** (U24): the login methods ("Password", "Passkey", "Oidc", "Weak"),
"PasswordLost" and "UserInvitation" are enabled by the configuration of the AuthCenter, never by the presence of their
package (a package brought by a closure no longer turns a login method on).

**Detect:** `AuthCenterOidcFeatureDriver`, `AuthCenterPasskeyFeatureDriver`, `AuthCenterOidcConfiguration`,
`AuthCenterPasskeyConfiguration`, `IAuthCenterSchemeConfiguration`, `LocalAuthCenter.GetSchemeSettings`; the keys
`"AuthCenterOidc"` or `"AuthCenterPasskey"` in a configuration; an AuthCenter application (it references
CK.AppIdentity.AuthCenter.Local) that references a login provider (CK.DB.User.UserPassword, CK.DB.Actor.WeakActor) without
its family; an AuthCenter (`"Local": { "AuthCenter": ... }`, `c["Local:AuthCenter"] = "true"` in a test) whose section
doesn't list the login methods, "PasswordLost" (CK.UserProfile.UserPassword.Lost) or "UserInvitation"
(CK.UserManagement.UserInvitation) that it uses.

**Do:**
1. **An AuthCenter references the families of its login methods:** CK.AppIdentity.AuthCenter.Password for "Basic" and
   CK.AppIdentity.AuthCenter.Weak for "Weak" (from Auth3.Auth3.App, CK-Sample-AspNetAuth):

   ```xml
   <PackageReference Include="CK.AppIdentity.AuthCenter.Password" Version="4.0.0-0.uc..." />
   <PackageReference Include="CK.AppIdentity.AuthCenter.Weak" Version="4.0.0-0.uc..." />
   ```

   A test that lists the types adds `typeof( Password.AuthCenterPasswordOption )` and `typeof( Weak.AuthCenterWeakOption )`;
   `AddAuthCenterApplication` (CK.Testing.Engine.AppIdentity.AuthCenter) brings both.
2. **The section of the AuthCenter lists each option that it uses**, `true` or its section (from the central
   `ckonf.jsonc` of CK-Sample-AspNetAuth):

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

   `AuthCenterApplicationTestingExtensions.DefaultIdentity` (CK.Testing.Engine.AppIdentity.AuthCenter) declares
   "Password" and "Weak", the two families of its `AuthCenterApplicationAssemblies`. List only the options whose package
   is in the App: a key of an option that is not installed is an unknown key of the AuthCenter (an error). A
   `"AuthCenterOidc": false` (or `"AuthCenterPasskey": false`, `"Password": false`) that turned a family off is removed.
3. **A test that lists the types of a family** lists the option instead (from CK.AppIdentity.AuthCenter.Tests'
   `AuthCenterApp`):

   ```csharp
   engine.FirstBinPath.Types.Add( typeof( Oidc.AuthCenterOidcOption ), typeof( Oidc.AuthCenterOidcHttpClient ) );
   engine.FirstBinPath.Types.Add( typeof( Passkey.AuthCenterPasskeyOption ), typeof( Passkey.AuthCenterPasskeyHandlers ) /* ... */ );
   ```

   A test without engine registers the option: `services.AddPartyComponentOptions( typeof( Oidc.AuthCenterOidcOption ) )`
   (CK.Testing.AppIdentity), with `services.AddSingleton<Oidc.AuthCenterOidcHttpClient>()`.
4. **A family of its own** is an option of the AuthCenter that takes its model and creates the family (from
   CK.AppIdentity.AuthCenter.Oidc):

   ```csharp
   [PartyFeatureOption( "Oidc" )]
   public sealed class AuthCenterOidcOption : IPartyComponentOption<LocalAuthCenterFeatureDriver>, IAuthCenterSchemeFamilyOption
   {
       public AuthCenterOidcOption( AuthCenterOidcOptionConfiguration configuration, AuthCenterOidcHttpClient http, IEnumerable<ILoginProvider> providers )
       {
           _http = http;
           _providers = providers;
           Schemes = OidcSchemeOptions.Create( configuration );
       }

       public IAuthCenterScheme CreateFamily( IActivityMonitor monitor, ILocalParty local ) => new AuthCenterOidc( Schemes, _http.Client, _providers );
   }
   ```

   Its feature driver and its `IAuthCenterSchemeConfiguration` are removed. A secret of the family is a
   `ConfigurationSecretValue` property of its model (`OidcSchemeConfiguration.ClientSecret`: U20).

**Behavior:**
- The families are created for every local Authentication Center, the run-time tenants included, right after its
  `LocalAuthCenter`; `LocalAuthCenter.SchemeFamilies` lists them as before.
- **A scheme without an enabled family is not available:** `IGetLoginSchemesQCommand` lists the schemes of the enabled
  families whose provider is registered (nothing without a local AuthCenter), and the login of any other scheme fails with
  `"Authentication.UnknownScheme"`: an AuthCenter that doesn't list "Password" has no "Basic" login (the same for "Weak",
  "Passkey" and "Oidc"). The password management commands are not affected.
- "PasswordLost" without "Password" (or without the "MailSender" feature of the party) is an error once declared; it was
  disabled silently when it was there by default.
- An invalid section of a family fails the setup of the party (U27); a sub-section of the AuthCenter that is not an
  option of an installed package is an error.
- "CngKeyStore" (the keys of a party in the TPM) and "StaticFiles" (the cache and security headers of a client
  application) stay opt-out.

**Check:** no type of the Detect list is left; the scheme listing of the AuthCenter shows the same schemes as before; the
lost password and the invitations work. CK-Sample-AspNetAuth, CK-Ng-Admin, CK-Ng-User-UserProfile and
CK-Ng-Zorro-Contrib are migrated this way.

## U40. The payload of the "Oidc" login provider is an `IOidcLoginPayload`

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

## U41. The Cris channel of a remote has a frontier

The Cris channel of a remote (CK.AppIdentity.Cris, CK-AppIdentity-Transport) lets in only what its **frontier** lets
in: the `"Frontier"` of its `"CrisChannel"`. There is no implicit frontier.

**Detect:** a `"Remotes"` in an `"AppIdentity"` section (a `ckonf.jsonc`, a test configuration) of an App that has the
Cris channel (a reference to CK.AppIdentity.Cris, directly or through CK.AppIdentity.AuthCenter or another package),
without a `"Frontier"` in its `"CrisChannel"` nor in a `"Defaults"` above it.

**Do:**

The frontiers are compiled by the engine CK.AppIdentity.Cris.Engine (CK-AppIdentity-Transport, the version line of
CK.AppIdentity.Cris), that CK.AppIdentity.Cris requires: every builder, or test project, whose App has the Cris channel
references it, next to its other engines (otherwise the build fails: "The models require 1 engine(s) that can't be
loaded: ... 'CK.AppIdentity.Cris.Engine', required by 'CK.AppIdentity.Cris'"):

```xml
<PackageReference Include="CK.AppIdentity.Cris.Engine" Version="..." />
```

A test project that uses CK.Testing.Engine.AppIdentity.Cris or CK.Testing.Engine.AppIdentity.AuthCenter has it through
them.

Write the frontier once, in a "Defaults" above the remotes. In a central `ckonf.jsonc`, in the defaults of every App:

```jsonc
"Defaults": {
  "App": {
    "AppIdentity": { "Defaults": { "CrisChannel": { "Frontier": { "Types": [ "AllExchangeable" ] } } } }
  }
},
```

In the `"AppIdentity"` of one App: `"Defaults": { "CrisChannel": { "Frontier": { "Types": [ "AllExchangeable" ] } } }`. "AllExchangeable"
is what the channel let in so far: every command that the party accepts from the remote (its exposure, and the System
for an `[Internal]` one). A remote can be given less:

```jsonc
"Remotes": {
  "Worker": { "CrisChannel": { "Frontier": { "Types": [ "Acme.IProcessOrderCommand, Acme", "*, Acme.Reports" ] } } }
}
```

A frontier is always an object, `{ "Types": [ ... ], "ExcludedTypes": [ ... ] }` (the exclusions win; a single string is
one entry). An entry is "AllExchangeable", "None" (no command), the name of a frontier of the App (its `"Cris": {
"Frontiers": { "Name": { "Types": [ ... ] } } }`), an assembly-qualified type, or `"*, Assembly"` (the exchangeable types
of an assembly but its `[Private]` commands and events).

The tests that run their applications with CK.Testing.Engine.AppIdentity.Cris (`RunningApplication`,
`CreateCrisSenderApplicationAsync`, `CreateCrisListenerApplicationAsync`) have nothing to do: their remotes have
"AllExchangeable".

**Behavior:**
- At build time (and when the configurator saves): a remote, or a remote template, without a frontier is an error
  ("has the "CrisChannel" without a "Frontier""), so are a frontier that isn't an object ("must be an object"), a
  frontier without "Types", an unknown name or type, and a `"Filter"` written in a `"CrisChannel"`. A command named in
  the frontier of a remote that the party doesn't accept from it is a warning.
- The build compiles each frontier and burns the name of its filter next to it, in the `"Filter"` of the same
  `"CrisChannel"` (written by the build only), and the frontier absent: the run time reads that name. A remote
  declared at run time (an instance of a fleet, an enlisted party) has the frontier of its template or of a "Defaults"
  above it; a remote without a compiled frontier is refused (an error, no channel).
- What a remote sends is read with its frontier: a command outside it can't be read ("Unable to read the command."),
  the inner command of a routed command too (with the frontier of the last hop). Each side advertises only the commands
  of its frontier.
- The `architecture.md` of the host has "The Cris channels": the frontiers, their accepted commands (from inside the
  System and from outside), each remote with its frontier and the commands that it names and can't send. The
  configurator shows them in "Its commands".

**Check:** the build has no "without a "Frontier"" error nor a missing CK.AppIdentity.Cris.Engine; the `architecture.md`
of a host whose party has remotes has "The Cris channels".

## U42. The TypeScript clients are the targets: the TypeScript aspect is gone

The TypeScript engine (CK.TypeScript.Engine) generates the clients of the party of an App that declare the "TypeScript"
client feature (U29): the configuration of a target is the "TypeScript" section of its client, read by its model
`TypeScriptClientConfiguration`. The engine aspect and its configuration objects are gone, with the settings that
applied to the whole engine run.

**Detect:**
- In code: `TypeScriptAspectConfiguration`, `TypeScriptBinPathAspectConfiguration` (`EnsureAspect<...>`,
  `AddOtherConfiguration`), `PascalCase`, `DeferFileSave`; a use of what `EnsureTypeScriptConfigurationAspect` returns
  (`.TargetProjectPath`, `.Types`, `.ActiveCultures`, `.IntegrationMode`, `.AspectConfiguration`...).
- In a TypeScript code generator: `ITypeScriptContextInitializer.BinPathConfiguration`,
  `TypeScriptContext.BinPathConfiguration`, `TypeScriptContext.CodeContext`, `TypeScriptRoot.Memory`,
  `TypeScriptRoot.PascalCase`, the static `TypeScriptRoot.ToIdentifier( name, pascalCase )`.
- In a TypeScript engine: `ITSCodeGeneratorFactory`, `ITSCodeGeneratorAutoDiscovery`, the non generic
  `TypeScriptGroupOrPackageAttributeImplExtension`, `OnResSpaceAvailable`, a constructor `( IActivityMonitor monitor, ...,
  Type type )` or `( ... attr, Type type )` in an implementation of a TypeScript attribute; a TypeScript attribute that
  derives from `ContextBoundDelegationAttribute`.
- In a project: a reference to CK.Cris.TypeScript; in a builder or a test project, a reference to CK.Cris.AspNet.Engine.

**Do:**
1. **The settings of the engine run are keys of each client:** `LibraryVersions`, `IgnoreVersionsBound` and
   `GenerateDocumentation` (true by default) are keys of the "TypeScript" section of a client, with the other ones
   (`TypeScriptClientConfiguration`, all `[Compile]`). `PascalCase` and `DeferFileSave` are gone: the generated names
   are camel case, and the files are saved at the end of the run.
2. **A test declares a client, not an aspect:** `EnsureTypeScriptConfigurationAspect( targetProjectPath, packages )`
   (CK.Testing.Engine.TypeScript) declares a party and its client "Client" in the configuration of the AppContext
   (`App:AppIdentity:Local:PartyClient:Client`) and returns the `JsonObject` of its "TypeScript" section: set the keys of
   the client's model there. With a client name, it declares another client. `EnsureTypeScriptClient( name, packages )`
   declares a client without setting its target project. The `packages` are TypeScript packages (anything else throws):
   they are the roots of the client (its `"Types"`) and are added to the BinPath. A test generates what production
   does: the types that its packages register and its frontier (U43). A Poco type that it needs is in the BinPath and in
   its frontier (`EnsureCrisFrontier()` lets in all the exchangeable ones) or registered by a test package
   (`[TypeScriptPackage]`, `[RegisterTypeScriptType<T>]`) added to the BinPath only (added by the helper, it would
   restrict the packages of the client). The `"App"` section of the configuration of the AppContext holds the client: a
   test that also configures it adds its keys after the helper (assigning `"App"` replaces the client). From
   CK-Ng-User-UserProfile's `UserPasswordLostTests`:

   ```csharp
   configuration.FirstBinPath.Types.Add( typeof( IGetUserProfileQCommand ),
                                         typeof( ISendForgotPasswordEmailCommand ),
                                         typeof( IRecoverPasswordCommand ),
                                         typeof( IO.User.UserPassword.ISetPasswordCommand ),
                                         typeof( IUserProfile ) );
   var tsConfig = configuration.FirstBinPath.EnsureTypeScriptConfigurationAspect( targetProjectPath ).EnsureCrisFrontier();

   tsConfig["ActiveCultures"] = new JsonArray( "fr" );
   // (...)
   configuration.EnsureAppContextConfiguration()["App"]!["Globalization"] = JsonNode.Parse( """{ "ActiveCultures": "fr" }""" );
   ```

   Two clients, from CK-Cris-TypeScript's `TypeFilterTests`:

   ```csharp
   // The default client ("Client:Client") exchanges the IPlainFilteredCommand.
   configuration.FirstBinPath.EnsureTypeScriptConfigurationAspect( targetProjectPath ).EnsureCrisFrontier( typeof( IPlainFilteredCommand ) );
   // The "Other" client ("Client:Other") exchanges the IOtherFilteredCommand.
   configuration.FirstBinPath.EnsureTypeScriptConfigurationAspect( "Other", targetProjectPath.RemoveLastPart().AppendPart( targetProjectPath.LastPart + "_Other" ) )
                             .EnsureCrisFrontier( typeof( IOtherFilteredCommand ) );
   ```

   The Poco types of a client that gets the TypeScript of the Cris commands are its Cris frontier (U43).

3. **CK.Cris.TypeScript is retired (U1):** reference CK.TypeScript.Cris.AspNet instead (CK.Ng.Cris.AspNet does). The
   Cris clients are four packages of CK-Cris-TypeScript:
   - CK.Cris.PartyClient: the "Cris" client feature (`CrisClientFeature`, namespace `CK.Cris`), the frontier of a client;
   - CK.TypeScript.Cris: the TypeScript of the commands (`TypeScriptCrisCommandGenerator`, it brings the feature), without
     a transport;
   - CK.Cris.AspNet: the "/.cris" endpoint (`CrisAspNetService`, it brings the feature), without TypeScript;
   - CK.TypeScript.Cris.AspNet: the `HttpCrisEndpoint` (`HttpCrisEndpointGenerator`, it brings the generator and the
     endpoint).

   A builder or a test project references the engines of the models of its App: one that generates the TypeScript of
   the commands (CK.Ng.Cris.AspNet, CK.Cris.AspNet.Authentication...) references CK.TypeScript.Cris.AspNet.Engine instead
   of CK.Cris.AspNet.Engine (it brings CK.Cris.AspNet.Engine, CK.TypeScript.Cris.Engine and CK.Cris.PartyClient.Engine).
   Without it, the build fails with "The models require 3 engine(s) that can't be loaded" and names them.

   The last version of CK.Cris.TypeScript is a tombstone: a project that depends on it fails to build (`CKDEPRECATED`). A
   `[assembly: PreserveAssemblyReference( typeof( CK.Cris.TypeScriptCrisCommandGenerator ) )]` still compiles: it
   preserves the reference to CK.TypeScript.Cris. A test that generates the TypeScript of its commands registers
   `HttpCrisEndpointGenerator` (`CrisAspNetService` alone brings no TypeScript). From CK-Cris-TypeScript's `TypeFilterTests`:

   ```csharp
   configuration.FirstBinPath.Types.Add( typeof( IPlainFilteredCommand ),
                                         ...
                                         typeof( HttpCrisEndpointGenerator ) );
   ```
4. **A TypeScript code generator** reads the configuration of its client with `ITypeScriptContextInitializer.Configuration`
   and `TypeScriptContext.Configuration` (`TypeScriptTargetConfiguration`, CK.TypeScript.Engine) instead of
   `BinPathConfiguration`. `TypeScriptRoot.ToIdentifier( name )` is camel case (`TypeScriptRoot.PascalCase` and the static
   overload are gone). `TypeScriptContext.CodeContext` and `TypeScriptRoot.Memory` are gone: a generator that needs
   an engine service is created by an engine handler (an `EngineAttributeImpl`, CK.Engine.ReaDI) that takes it and adds
   the generator to the `TypeScriptInitializer` of the client. The handler runs in the clients whose type set contains
   its decorated type. From CK-TS-Angular (`CKGenAppModule` in CK.TS.Angular, its engine in CK.TS.Angular.Engine):

   ```csharp
   [AngularCodeGenerator]
   public static class CKGenAppModule
   {
   ```

   ```csharp
   public sealed class AngularCodeGeneratorAttribute : EngineAttribute
   {
       public AngularCodeGeneratorAttribute()
           : base( "CK.TS.Angular.Engine.AngularCodeGeneratorImpl, CK.TS.Angular.Engine" )
       {
       }
   }
   ```

   ```csharp
   [ReaDI]
   public partial class AngularCodeGeneratorImpl : EngineAttributeImpl<ICachedType, AngularCodeGeneratorAttribute>
   {
       [ReaDI]
       public void AddAngularGenerator( IActivityMonitor monitor, TypeScriptGenContext target, TypeScriptInitializer initializer )
       {
           if( initializer.Configuration.IntegrationMode != CKGenIntegrationMode.Inline )
           {
               monitor.Error( $"Angular application requires Inline IntegrationMode. '{initializer.Configuration}' mode is not supported." );
               return;
           }
           initializer.AddGlobalGenerator( new AngularCodeGen() );
       }
   ```

   `ITSCodeGeneratorFactory` is gone: a global generator is always added by an engine handler, even one that needs
   nothing more than the initializer.
5. **A TypeScript attribute is an engine attribute, its implementation an engine attribute implementation**
   (`EngineAttributeImpl`, CK.TypeCache): its constructor takes nothing, and what the constructor checked moves to
   `protected override bool OnInitialized( IActivityMonitor monitor )`, which calls the base first and returns false on
   error. A specialization of `[TypeScriptPackage]`, `[TypeScriptGroup]` or `[TypeScriptType]` keeps its base attribute
   (`[TypeScriptPackage]` and `[TypeScriptGroup]` are `EngineAttribute`, `ITypeScriptGroupOrPackageAttribute`).
   - **A package specialization** (`TypeScriptGroupOrPackageAttributeImpl`) carries `[ReaDI]` on its class: it is an
     engine handler, and `[ReaDI]` is not inherited. The hooks `OnCreateResPackageDescriptor` and `OnResPackageAvailable`
     keep their signatures; `OnResSpaceAvailable` is gone. From CK-TS-Angular's `NgModuleAttributeImpl`:

     ```csharp
     [ReaDI]
     public class NgModuleAttributeImpl : TypeScriptGroupOrPackageAttributeImpl
     {
         string _kebabName = string.Empty;

         protected override bool OnInitialized( IActivityMonitor monitor )
         {
             bool success = base.OnInitialized( monitor );
             var type = DecoratedType;
             if( !typeof( NgModule ).IsAssignableFrom( type ) )
             {
                 monitor.Error( $"[NgModule] can only decorate a NgModule: '{type:N}' is not a NgModule." );
                 success = false;
             }
             success &= NgComponentAttributeImpl.CheckComponentName( monitor, type, "Module", out _kebabName, out _ );
             SetTypeScriptFolder( TypeScriptFolder.AppendPart( _kebabName ) );
             return success;
         }
     ```

   - **An extension of a package** (the attribute was a `ContextBoundDelegationAttribute`) is a
     `ChildEngineAttribute<ITypeScriptGroupOrPackageAttribute>` declared after the package's attribute. Its
     implementation derives from `TypeScriptGroupOrPackageAttributeImplExtension<TAttr>` (its `Attribute` is typed:
     remove the `new Attribute` property) and carries `[ReaDI]`. From CK-TS-Angular's `[NgProvider]`:

     ```csharp
     [AttributeUsage( AttributeTargets.Class, AllowMultiple = true, Inherited = false )]
     public sealed class NgProviderAttribute : ChildEngineAttribute<ITypeScriptGroupOrPackageAttribute>
     {
         public NgProviderAttribute( string providerCode, string? sourceNameSuffix = null )
             : base( "CK.TS.Angular.Engine.NgProviderAttributeImpl, CK.TS.Angular.Engine" )
     ```

     ```csharp
     [ReaDI]
     public partial class NgProviderAttributeImpl : TypeScriptGroupOrPackageAttributeImplExtension<NgProviderAttribute>
     {
         /// <inheritdoc/>
         protected override bool OnResPackageAvailable( IActivityMonitor monitor,
                                                        TypeScriptContext context,
                                                        TypeScriptGroupOrPackageAttributeImpl tsPackage,
                                                        ResSpaceData spaceData,
                                                        ResPackage package )
         {
             var angular = context.GetAngularCodeGen();
             var source = Type.ToCSharpName() + Attribute.SourceNameSuffix;
             angular.AddNgProvider( Attribute.ProviderCode, source );
             return true;
         }
     }
     ```

   - **A `[TypeScriptType]` specialization**'s implementation derives from `TypeScriptTypeAttributeImpl` (an
     `EngineAttributeImpl`, not a handler: its `Type` is the decorated type) and can implement `ITSCodeGeneratorType`.

**Behavior:**
- **The targets are the TypeScript clients:** each client of the party of an App that declares "TypeScript" is
  generated, with the members of its type set: a type that its type set excludes is ignored, with its TypeScript
  attributes. The TypeScript packages of a client are selected among them (CK.TypeScript's README: "Selecting the
  packages of a client").
- **The TypeScript space of an App** is its TypeScript packages and groups and the abstractions that they implement: a
  relation of a TypeScript package (`[Requires]`, `[Children]`, `[AlsoRegisterType]`...) to another resource group (an
  option, a party component) is ignored, it belongs to another space. It failed the selection ("... that is not a
  candidate package").
- **A resource space ignores a type that a package also registers when it is not a resource group** (CK.ResourceSpace):
  it is registered for the other engines. It was registered as a package of the space, and failed.
- **`[CrisRoute<T>]` brings the `CrisAspNetService`** that serves the route: an App that declares a route has the
  "/.cris" endpoint.
- **The code of the packages follows the resource space:** the packages and their extensions generate their code in the
  order of the space (a package after the packages it requires), the order of the Angular providers of
  `CKGenAppModule.Providers` included. It was the order of their registration.
- **The global generators are added in the order of their engine handlers** (by the name of their decorated type).
- **A legacy TypeScript attribute implementation is no longer read:** a `[ContextBoundDelegation]` TypeScript generator
  or package extension is silently ignored.
- **A package specialization or an extension whose class lacks `[ReaDI]` fails the build** ("must carry [ReaDI]"), and
  so does an extension declared before its package's attribute (the type cache: its parent attribute is missing).

**Check:** no `TypeScriptAspectConfiguration`, `TypeScriptBinPathAspectConfiguration`, `PascalCase`, `DeferFileSave`,
`ITSCodeGeneratorFactory`, TypeScript `ContextBoundDelegationAttribute` nor CK.Cris.TypeScript reference is left; the engine runs and the `ck-gen` of the clients is unchanged. CK-TypeScript,
CK-TS-Angular, CK-Cris-TypeScript, CK-Ng-SiteMap, CK-Observable-Domain and CK-Ng-User-UserProfile are migrated this
way.

## U43. A client application has a Cris frontier

A client application (a client of the party of an App) sends to the "/.cris" endpoints of its host only what its
**frontier** lets out: the `"Frontier"` of its `"Cris"` client feature (`CrisClientFeature`, CK.Cris.PartyClient,
CK-Cris-TypeScript). Its requests are read with it: their filter is `"Client:{Name}"`. There is no implicit frontier, and
the `TypeFilterName` of the TypeScript clients is gone.

**Detect:**
- In a `ckonf.jsonc` (or a test configuration): a client with `"TypeScript"` in an App that has the TypeScript of the
  commands (CK.TypeScript.Cris, directly or through a package like CK.TypeScript.Cris.AspNet or CK.Ng.Cris.AspNet), or a
  client that sends commands to "/.cris" (CK.Cris.AspNet), without `"Cris": { "Frontier": ... }`; a
  `"TypeFilterName"` in a `"TypeScript"` section; a Cris command in the `"Types"` of a client.
- In code: `TypeFilterName` on `TypeScriptClientConfiguration`, `TypeScriptClientFeature` or
  `TypeScriptTargetConfiguration`; a raw request to "/.cris" or "/.cris/auth" whose `TypeFilterName` is `TypeScript...`
  or missing; in TypeScript, a `new HttpCrisEndpoint( axios, url, typeFilterName )`.
- In a test: `EnsureTypeScriptConfigurationAspect` or `EnsureTypeScriptClient` whose App has the TypeScript of the
  commands, without `EnsureCrisFrontier`.

**Do:**
1. **Give each client a frontier**, next to its "TypeScript". From the App of the Admin of CK-Sample-AspNetAuth:

   ```jsonc
   "PartyClient": {
     "App": {
       "NgApp": { "RequestPath": "/", "DevServerPort": 4300 }, "Hosting": true,
       "Cris": {
         "Frontier": {
           "Types": [ "*, CK.IO.Actor", "*, CK.IO.UserProfile", "*, CK.IO.AppIdentity.Enlistment", ... ]
         }
       }
     }
   }
   ```

   The syntax is the one of the frontier of a remote (U41): an object, `{ "Types": [ ... ], "ExcludedTypes": [ ... ] }`,
   whose entries are "AllExchangeable" (every public command of the App), "None" (no command: the protocol only), the
   name of a frontier of the App, an assembly-qualified type, or `"*, Assembly"`. A client sends the public commands only: an
   `[Internal]` command named in its frontier is an error (a glob skips them). Start with the assemblies of the commands
   in its previous `ck-gen` (`ck-gen/CK/...`): the build lists the commands that its packages need and that are missing.
   The remote login callback (`IRemoteLoginCallbackCommand`) is built by its endpoint: it is `[Internal]`, a glob of
   CK.IO.Authentication skips it. A client whose `"Types"` restrict its type set lists the type of the feature, as for its other
   client features (a key doesn't bring its feature in): `"CK.Cris.CrisClientFeature, CK.Cris.PartyClient"`.
2. **A command in the `"Types"` of a client moves to its frontier:** the frontier brings its types (a Poco listed without
   TypeScript settings is a warning: "it is useless"). From the MiniApp of CK-Sample-AspNetAuth, whose `"Types"` lose
   `"CK.Sample.Front.IFrontInfoQCommand, Auth3.Front.App"`:

   ```jsonc
   "Cris": { "Frontier": { "Types": [ "CK.Sample.Front.IFrontInfoQCommand, Auth3.Front.App" ] } }
   ```

3. **Remove the `"TypeFilterName"` of a "TypeScript" section:** the filter of a client is `"Client:{Name}"`
   (`CrisClientFeature.FilterName`).
4. **A raw request to "/.cris" or "/.cris/auth" names the filter of its client:** `/.cris?TypeFilterName=Client:App`
   (it was `TypeScriptApp`). The generated `HttpCrisEndpoint` adds it: its constructor has no `typeFilterName` parameter
   (`new HttpCrisEndpoint( axios, crisEndpointUrl? )`). A .NET sender is not a client application: CK.Cris.HttpSender
   names "AllExchangeable" on "/.cris/auth" (nothing to do), and a middleware of your own that reads such requests calls
   `CrisAspNetService.HandleRequestAsync( ..., acceptAllExchangeable: true )`.
5. **A package that registers commands for the TypeScript of its clients** uses `[RegisterTypeScriptType<T>]` (U44; they must
   be in the frontier of the client); `[TypeScriptType]` on a Poco only carries its TypeScript settings. From
   CK-Observable-Domain's `ObservableSignalRPackage`:

   ```csharp
   [RegisterTypeScriptType<ISignalRObservableWatcherStartOrRestartCommand>]
   ```

6. **A test whose App has the TypeScript of the commands** gives its client a frontier with `EnsureCrisFrontier`
   (CK.Testing.Engine.TypeScript) on the section that `EnsureTypeScriptConfigurationAspect` returns: without argument,
   "AllExchangeable"; otherwise frontier entries (strings) or types. It removes the Pocos that the `"Types"` of the
   client list without TypeScript settings, and burns the `[Compile]` value as the App builder does. The raw requests
   of the test name `"Client:Client"` (the default client is "Client"). From CK-Cris-TypeScript's `TypeFilterTests`:

   ```csharp
   // The default client ("Client:Client") exchanges the IPlainFilteredCommand.
   configuration.FirstBinPath.EnsureTypeScriptConfigurationAspect( targetProjectPath ).EnsureCrisFrontier( typeof( IPlainFilteredCommand ) );
   ```

**Behavior:**
- At build time (and when the configurator saves): a client that has the "Cris" feature without a frontier is an
  error, and so is a TypeScript client without the feature in an App that has the TypeScript of the commands (`"...:Cris" has no "Frontier": there is no implicit frontier ...`); so are a frontier that doesn't parse, an
  unknown name or type and a named `[Internal]` command. A client served by its host (`"Hosting"`) with
  "AllExchangeable" is a warning ("Name the commands that it sends").
- The engine compiles each frontier (CK.Cris.PartyClient.Engine) into the type set of its client: its public commands and
  their types, and the protocol of a client (`ICrisCallResult`, `ICrisResultError`, `IAmbientValues`,
  `IAmbientValuesCollectCommand`, and `UserMessageLevel` when a package registers it), whose filter is
  `"Client:{Name}"`, and burns the frontier absent. The TypeScript of the client is this
  set: a type that a package registers outside it is an error ("The Poco type '...' is registered by ... but it is not
  in the Cris frontier of the client '...'. Add "*, Assembly" (or the type) to the "Cris:Frontier:Types" of the client ...").
- At run time, "/.cris" and "/.cris/auth" read a request with the filter of its client: a missing `TypeFilterName`, or
  one that is not the filter of a client, is a 400 Bad Request ("/.cris/auth" also accepts "AllExchangeable", that the
  .NET senders name); a command outside the frontier of the client can't be read. "/.cris/net" (the .NET clients) and
  the WebApi routes are unchanged.
- The `architecture.md` of the host has "The Cris clients": each client, its frontier, its filter and its commands.
  The configurator shows them in "Its commands", and the clients that can send each command.

**Check:** no `"TypeFilterName"` is left in a "TypeScript" section; the build has no frontier error; the raw requests
name `"Client:{Name}"`; the `architecture.md` of a host that serves "/.cris" has "The Cris clients".

## U44. `[RegisterPocoType]` is gone: `[AlsoRegisterType<T>]` registers the Poco types

`[RegisterPocoType( typeof( T ) )]` (CK.Abstractions) is gone: an `[AlsoRegisterType<T>]` (CK.Abstractions, CK-Abstractions,
namespace `CK.Core`) does what it did. CK.Poco.Engine registers in the Poco type system of an App the `[AlsoRegisterType]`
targets of the types of the App, and the `[OptionalAlsoRegisterType]` targets that the App contains, that can be Poco
types: an enum, a record, a collection, a basic type, an IPoco. The other targets (a service, a real object) are not
concerned.

`AlsoRegisterTypeAttribute<T>` is no longer sealed, and the type cache sees a specialization as an `[AlsoRegisterType<T>]`.
CK.TypeScript's `[RegisterTypeScriptType( typeof( T ) )]` becomes **`[RegisterTypeScriptType<T>]`**, a specialization
with the same TypeScript settings (`Folder`, `FileName`, `TypeName`, `SameFolderAs`, `SameFileAs`).

**Detect:** `RegisterPocoType` and `RegisterTypeScriptType(` in the `.cs` files; a class that derives from
`RegisterPocoTypeAttribute`.

**Do:**
- `[RegisterPocoType( typeof( X ) )]` becomes `[AlsoRegisterType<X>]` (up to 8 types in one attribute:
  `[AlsoRegisterType<X, Y>]`). From End-of-Life CK-StObj's `CollectionTests`:

  ```csharp
  [AlsoRegisterType<List<int>>]
  [AlsoRegisterType<List<object>>]
  [AlsoRegisterType<object[]>]
  ```

  A nullable reference type in a type argument is refused (`[AlsoRegisterType<List<IItem?>>]`: error CS8970, the type
  "cannot be represented in metadata"): write `[AlsoRegisterType<List<IItem>>]`, the same type at run time (`typeof`
  erased the `?`).

- `[RegisterTypeScriptType( typeof( X ) )]` becomes `[RegisterTypeScriptType<X>]` (one type per attribute; its settings
  are named arguments, as before: `[RegisterTypeScriptType<X>( Folder = "..." )]`). From CK-TS-Angular's `ZorroPackage`:

  ```csharp
  [RegisterTypeScriptType<SimpleUserMessage>]
  [RegisterTypeScriptType<UserMessageLevel>]
  ```

  The two replacements are regular expressions: `\[RegisterTypeScriptType\( typeof\( (.+?) \) \)\]` by
  `[RegisterTypeScriptType<$1>]`, `\[RegisterPocoType\( typeof\( (.+?) \) \)\]` by `[AlsoRegisterType<$1>]`.
- A specialization of `RegisterPocoTypeAttribute` derives from `AlsoRegisterTypeAttribute<T>` (a generic attribute class:
  `public sealed class MyRegisterAttribute<T> : AlsoRegisterTypeAttribute<T>`). It is no longer an engine attribute: it
  has no implementation.

**Behavior:**
- The target comes with the decorated type in every type set, as any `[AlsoRegisterType]` target: a package whose
  `[RegisterTypeScriptType<X>]` names a type that a type set excludes (the `"ExcludedTypes"` of an App or of a client) is
  an error: `Type 'X' is excluded from BinPath '...' (by '...') but '...' requires it (its [AlsoRegisterType<X>], or an
  attribute that brings it on the type or on one of its members).` `[RegisterPocoType]` registered it whatever the
  exclusions.
- On a type that is not a TypeScript package, `[RegisterTypeScriptType<X>]` is an `[AlsoRegisterType<X>]`: its
  TypeScript settings are ignored, as before.
- Every Poco-compliant target is registered, a basic type too: `RawCrisReceiver`'s
  `[AlsoRegisterType<..., NormalizedCultureInfo, ...>]` (meant for its services) puts `NormalizedCultureInfo` in the Poco
  type system, and the generated `CTSType.ts` of every Cris client imports it (its `codeDefault` is created on first
  use since: `CTSType.ts` can be the first module loaded).
- The immutable Poco generator (CK.Abstractions) gives a twin to the records of the assembly that an
  `[AlsoRegisterType<...>]` or an `[OptionalAlsoRegisterType<...>]` (or a specialization) reaches, as it did for
  `[RegisterPocoType]`.

**Check:** no `RegisterPocoType` nor `RegisterTypeScriptType(` is left; the engine runs. CK-TS-Angular,
CK-Cris-TypeScript, CK-Ng-Admin, CK-Ng-User-UserProfile, CK-Observable-Domain, CK-AppHost-Desktop, CK-Configurator and
CK-Sample-AspNetAuth are migrated this way.

## U45. The spaces: an Angular package is an `[NgPackage]`

A **space** groups the types that a client feature handles: the TypeScript packages for "TypeScript", the Angular
components, modules and packages for "NgApp". It is a **space kind**: an interface that extends `ISpaceKindAttribute`
(CK.Abstractions, namespace `CK.Core`) and only space kinds. A type is in a space when one of its own attributes
implements its space kind; a space kind may extend another one, and a type of the extending space is in both.

- CK.TypeScript: `ITypeScriptSpaceKindAttribute`, extended by `ITypeScriptGroupOrPackageAttribute`: every TypeScript
  package and group is in the TypeScript space.
- CK.TS.Angular: `INgAppSpaceKindAttribute` (it extends the TypeScript space kind), implemented by `[NgComponent]`,
  `[NgModule]`, `[NgProvider]`, `[NgProviderImport]`, `[NgLocales]`, `[NgLocalesImport]` and the new **`[NgPackage]`**
  (namespace `CK.TS.Angular`): the `[TypeScriptPackage]` of an Angular package.
- A client feature declares its space: `PartyClientFeatureAttribute.Space` (CK.AppIdentity.PartyClient).
  `[PartyClientFeature( "TypeScript", Space = typeof( ITypeScriptSpaceKindAttribute ) )]`,
  `[PartyClientFeature( "NgApp", Space = typeof( INgAppSpaceKindAttribute ) )]`.

Two rules follow, checked by the engines:

- **The space rule** (CK.Engine's type set, for every App): a type of a space that includes a type of another space
  (its `[Requires]`, `[Children]`, `[Package]` or `[AlsoRegisterType]`, not their optional forms) must be in that space
  too: `'AcmePackage' includes 'AdminPageComponent' (its [Requires]) that is in the space of INgAppSpaceKindAttribute:
  'AcmePackage' must be in it too (one of its attributes must implement INgAppSpaceKindAttribute), or must not include
  it.` A type in no space is free.
- **The spaces of a client** (CK.AppIdentity.PartyClient.Engine): a type of the `"Types"` of a client that is in a space
  must be in the spaces of the client's features: `"...:PartyClient:MiniApp:Types": the type '...' is in the space of
  INgAppSpaceKindAttribute that the declared features of the client 'MiniApp' don't cover: declare "NgApp" or remove
  it.` A `Space` that is not a space kind is an error too.

**Detect:** the `[TypeScriptPackage]` of the projects that reference CK.TS.Angular (directly or through a package);
the engine reports the others (the space rule).

**Do:**
- An Angular package (its resources are Angular code, or it requires an Angular package, component, module or provider)
  is an `[NgPackage]`: replace `[TypeScriptPackage` by `[NgPackage` and add `using CK.TS.Angular;`. Its arguments are the
  same (`[NgPackage( IsOptional = true )]`). From CK-Cris-TypeScript's `CrisAspNetPackage` (its providers are Angular
  code):

  ```csharp
  [NgPackage]
  [Requires<AxiosPackage>]
  [NgProviderImport( "AXIOS, HttpCrisEndpoint" )]
  [NgProvider( "{ provide: HttpCrisEndpoint, useFactory: () => new HttpCrisEndpoint( inject( AXIOS ) ) }" )]
  public class CrisAspNetPackage : TypeScriptPackage
  ```

- A TypeScript package that is not Angular (a package of CK.Cris.AspNet.Authentication, of CK.TS.AspNet.WebSocketChannel,
  of CK.Observable.SignalRWatcher...) stays a `[TypeScriptPackage]`: it must not require an Angular type.
- A client whose `"Types"` names a type of a space declares the feature of that space ("TypeScript" for a TypeScript
  package, "NgApp" for an Angular one). The configurator reports it as the build does, with the fix that declares the
  feature.

**Behavior:**
- The `[TypeScriptPackage]` code generator handles an `[NgPackage]` as a `[TypeScriptPackage]`: nothing changes in the
  generated code.
- A type in no space in the `"Types"` of a client: see U46.
- The configurator's catalog records the space kinds of each type and the space of each client feature (its analysis
  format changes: the packages are analyzed again); the `"Types"` of a client offers the types of its App by space, and
  the packages of an App show their spaces as tags.

**Check:** the engine runs (no space error). CK-Cris-TypeScript, CK-Ng-Admin, CK-Ng-SiteMap, CK-Ng-User-UserProfile,
CK-Ng-Zorro-Contrib, CK-Observable-Domain, CK-AppHost-Desktop, CK-Configurator and CK-Sample-AspNetAuth are migrated this
way.

## U46. The set of a client: its features by their keys, the types of its spaces

The type set of a client (`TypeSetConfiguration`, named after the client) is computed from its section:

- **Its declared features are roots.** A key that declares a client feature (`true` or a section, not `false`) brings its
  type in the set of the client, with the options that it enables (written `true` or a section, or opt-out and not
  written `false`): `TypeSetConfiguration.DeclaredKeys` (read by the App builder, `ReadDeclaredKeys`), resolved by the
  engine among the configurable types of the App. They don't restrict the set: a client without `"Types"` still has
  every package of its App.
- **Its `"Types"` restrict it**, as before: its packages are the closure of its roots among the packages of its App.
- **`"*, Assembly"`** in its `"Types"` brings the types of the assembly that are in the spaces of its declared features
  (`IConfigurableTypeAttribute.Space`, CK.Abstractions, implemented by `PartyClientFeatureAttribute`), and restricts the
  set; a Poco type of the assembly is not brought (it travels by the frontier). One that brings nothing is a warning.
- **Its other types** are its written types that are not packages: the services and the real objects of its App are not
  members of its set (nothing reads them there). The `"Types"` of a client are packages: the frontier says which Poco
  types a client exchanges, a package registers the ones that its code needs (`[RegisterTypeScriptType<T>]`).
- **TypeScript has no `"Types"`:** `TypeScriptClientConfiguration.Types` is gone, with `TypeScriptTypeConfiguration`
  and the type name patterns. The TypeScript settings of a type are its `[TypeScriptType]` (the same for every client);
  a `[RegisterTypeScriptType<T>]` without settings keeps them, one whose settings differ is an error.

The engine of the clients (CK.AppIdentity.PartyClient.Engine) checks the `"Types"` and `"ExcludedTypes"` of a client:

- In `"Types"`: a client feature is redundant, a warning (`... the client feature '...NgAppClientFeature' is a root of
  the client 'MiniApp' by its key "NgApp": remove it.`); a Poco type is an error (`... the Poco type '...' is not a type
  of the client '...' (its "Types" are packages): a Poco travels by the frontier of the client (add it to its frontier)
  or a package of the client registers it: remove it.`); a type in no space of a client feature
  (a service, a real object, a party feature, a package in no space) is an error (`... is in no space of a client feature
  (a service): a client uses the services of its App, its types are the types of the spaces of its features: remove
  it.`); a type of a space follows U45.
- In `"ExcludedTypes"`: a service or a real object is an error (`... is not a type of the client '...' (a client uses the
  services of its App): remove it.`), a Poco type too (`... travels by the frontier of the client '...': exclude it from
  its frontier.`). A package, a client feature or an option can be excluded; a declared feature that is excluded is an
  error on its key (`... is not a member of the type set of the client '...': it is excluded (by the client, its party or
  its App).`).

**Detect:** the `"Types"` and `"ExcludedTypes"` of the clients (`"AppIdentity:Local:PartyClient:{Name}"`) in the
`ckonf.jsonc` files; a `"Types"` in their "TypeScript" section; in code, `TypeScriptTypeConfiguration`,
`TypeScriptTypeGlobConfiguration` or a type that is not a TypeScript package given to `EnsureTypeScriptConfigurationAspect`
or `EnsureTypeScriptClient`.

**Do:**
- Remove the client features from the `"Types"` of a client: their keys declare them. From CK-Sample-AspNetAuth's
  MiniApp:

  ```jsonc
  "MiniApp": {
    "Types": [ "CK.Ng.Cris.AspNet.CrisAspNetPackage, CK.Ng.Cris.AspNet" ],
    "NgApp": { "DevServerPort": 4201 },
    "Hosting": true,
    "Cris": { "Frontier": { "Types": [ "CK.Sample.Front.IFrontInfoQCommand, Auth3.Front.App" ] } }
  }
  ```

- Remove the services, real objects and party features from the `"Types"` and `"ExcludedTypes"` of a client; move a Poco
  type of its `"Types"` or its `"ExcludedTypes"` to its frontier (the frontier is exactly what is written), or, for a
  client without a frontier, register it by a package of the client (`[RegisterTypeScriptType<T>]`).
- Remove the `"Types"` of the "TypeScript" section of a client: its settings go to the `[TypeScriptType]` of the type
  (or of the package's `[RegisterTypeScriptType<T>]`, for a type of another assembly), the types it lists to the
  frontier or a package.
- In a test, give only TypeScript packages to `EnsureTypeScriptConfigurationAspect` and `EnsureTypeScriptClient` (U42).

**Behavior:**
- The configurator reports the same problems, with the fix "RemoveEntry" (the entry is removed from its list); the
  `"Types"` of a client offers the `"*, Assembly"` of the assemblies that have types in its spaces, and never a client
  feature.
- A set without configurable roots (a party, a set of a test) keeps the types of its parent.

**Check:** the engine runs (no warning on the `"Types"` of a client). CK-Sample-AspNetAuth is migrated this way.

## The final checklist

1. No package reference to a former name of U1 is left (a `CKDEPRECATED` error names it), no `CK.Engine.TypeCollector`
   nor `CK.Testing.AppIdentity.Cris` namespace, no `AddApplicationIdentityServiceConfiguration` (U1).
2. No `PFeature` is left: `[IsModel]`, `[IsModelDefiner]`, `[RemoveModel]` (U2).
3. No `[UnionType]`, `IUnionPocoType`, `PocoTypeKind.UnionType` nor `IPocoDirectory` is left; no code generator registers
   a Poco type (U3).
4. An `[AlsoRegisterType<T>]` whose target may be excluded, or must stay optional, is an `[OptionalAlsoRegisterType<T>]`
   (U4).
5. No `ForceRun`, `CanSkipRun`, `OnSkippedRun`, `RunSkipped`, `RunStatus.Skipped` nor `allowSkippedRun` is left (U5).
6. No `FluidAspectConfiguration` is left (U6).
7. Every builder has a `ckonf.jsonc` (its `"App"` or `"Apps"`, their `"AppIdentity"` section, the client applications with
   their features), no App has `"Assemblies"` nor `"DiscoverAssembliesFromPath"` nor a package (`"*, Assembly"`) in
   its `"Types"`, its `CKSetup.xml` has no `<BinPaths>`
   (or is gone), and the hosts' `appsettings.json` start with the "Generated" line, committed (U7).
8. A repository with a central `ckonf.jsonc` lists every AppContext in its `"AppContexts"` (each Builder is
   `{RootPath}/{Name}.Builder`), the Builders' `ckonf.jsonc` start with the "Generated from" line, and the App projects are
   named after the identity of their party (U8).
9. Each deployment (a `Deployment/#X` folder) writes its values per deployment, and its `ckonf.merged.json` is committed
   (U9).
10. A solution with deployments has its `Deployment/GenerateAssets.cs`; the builders that can't be deployed are left out
    (U10).
11. No `"ProjectCompileKeys"` is left, no host's run time configuration has a `[Compile]` value; each host has its
    generated `architecture.md`, committed (U11).
12. Every host's `Program.cs` is `return CK.Core.CKomposableAppHost.Run( args );`, every host project is
    `Microsoft.NET.Sdk` with `<OutputType>Exe</OutputType>`; a desktop deployment enables the "DesktopNgApp" option of its
    client's "NgApp" (U12).
13. Every root key of an App that the code reads by hand is declared by the assembly that reads it,
    `[assembly: ConfigurationHostSection( "Name" )]` (U13).
14. Every configuration model implements `IConfigurationModel`; a modeled type takes its model in its public constructor,
    a modeled feature driver specializes `ApplicationIdentityFeatureDriver<TModel>` and calls `GetModel( party )` (U14).
15. No service reads its settings by hand: a setting of an App is a configurable singleton, what the Apps of an
    AppContext share is a configurable real object; the hosts' `appsettings.json` have their sections at their root key
    (U15).
16. No reference to CK.Globalization.StObj, no `CK.Globalization.Engine` in a `CKSetup.xml`: `"Globalization"` is a root
    key of the App (U16).
17. The database is the root key `"SqlServer"` of the AppContext in `ckonf.jsonc`: no Setupable/SqlSetup aspect in a
    builder, no `AppIdentity:Local:SqlServer` key; the run time key is `"SqlServer:DefaultDatabaseConnectionString"` (U17).
18. A `"$LOCK"` restricts what must not change at run time; no Opened remote template has an `"AutoTrustKey"` other than
    `"Never"`; a contributor that reads a section of the hosts at start declares it (`DeclareInitSection`) (U18).
19. A value that the application changes while it runs is a `[Run]` property of a configurable singleton or real object;
    its App references CK.Cris.DynamicConfiguration (and CK.AppIdentity.DynamicConfiguration), its builder the engine
    (U19).
20. No secret value is left in a configuration file: a handle `{ "$SECRET": "<Name>" }`, its value in
    `#Dev/Secrets.json` in development (or a known, risk-free `"$DEV_DEFAULT"`), `Secrets:<Name>` elsewhere; a secret
    property is a `ConfigurationSecretValue` (U20).
21. An engine that needs a secret at build time reads its real object with `GenContext.TryReadBuildConfiguration` (U21).
22. No `"CK-AppIdentity"` key nor `"Parties"` is left (configuration files, user-secrets, environment variables, tests):
    the `"AppIdentity"` section keys its `"Remotes"` and its `"Tenants"`; no `ApplicationIdentityServiceConfiguration`,
    `ApplicationIdentityLocalConfiguration` nor `TenantDomainPartyConfiguration` is left (U22).
23. No `AllowFeatures` nor `DisallowFeatures` is left: the features are declared by their key (U23).
24. Every concrete feature driver calls `base( s )` and declares its feature with `[PartyFeature( "Name" )]` (with
    `OptOut = true` or `LocalOnly = true` when it applies), every concrete client feature with `[PartyClientFeature]`;
    every party component abstraction declares `[IsSingle]` or `[IsMultiple]` (U24).
25. No `PartyDescriptionFeatureDriver` nor `"PartyDescription"` key is left (U25).
26. Every key of a party is one of its own keys or a feature: the settings are in the sections of their feature
    (`"AuthCenterRemote": { "Anchored": true }`, not `Local:AuthCenterParty`), and no remote with
    "AuthCenterRemote" turns "CrisChannel" off (U26).
27. Every option declares its name (`[PartyFeatureOption]`, `[PartyClientFeatureOption]`) and takes its model or
    nothing: no `Initialize`, no `InitializeOptions`, no `IConfiguration` parameter (U27).
28. No `IPartyClientFactory`, `TypeScriptClient` nor `PartyClient` subclass is left: the clients are bags of client
    features (U28).
29. Every TypeScript client declares `"TypeScript"` (its TypeScript keys), no `"NgApp"` has a TypeScript key, no
    `ClientInfo` nor `ClientDirectory` is left (U29).
30. Every `Local:HttpEndpoint` has its `Urls` (or `Kestrel`) directly, `AddHttpEndpoint` is replaced by
    `ConfigureHttpEndpoint` and `Endpoints` by `Endpoint` (U30).
31. No `"Hosting"` has a `"RequestPath"` or a `"DevServerPort"`, no `"Types"` entry is an object, every
    `"ListeningAddress"` is keyed by transport type, no `"MetricsCsv"`/`"MetricsInfluxDb"` is left, no KeyManagement local
    key is in a `"Defaults"`, no driver reads its section by hand (U31).
32. No `AddTenantDomainAsync`, `AddPartiesAsync` nor `AddedDynamicParties` is left: the tenant domains are configured
    (U32).
33. A fleet's party name uses `{Name}` or `{Index}`, its hosts are started with `--Instance`; an Opened tenant template is
    keyed `"{Name}"` with a `"DomainName"` that ends with `/{Name}`; a custom `ICoreKeyStore` implements
    `DeleteAllKeys`; no test starts the same party twice at once (U33).
34. A deployed party that can't be approved by a code takes an enlistment ticket (`Local:KeyManagement:EnlistTicket`, an
    optional secret handle) (U34).
35. No `RouteHosts` is left; every party that designates an AuthCenter has it among its remotes; no route API is left
    (U35).
36. The stores created before this version are recreated in development; a Linux deployment encrypts its key ring
    (`KeyRingKey`) (U36).
37. No `"ObjectMixers"` key, no party-level `"Assemblies"` nor `"DefaultAssembly"`: they are the `"Mixers"` and the
    `"Assemblies"` of `"ObjectMixer"` (U37).
38. No `"EmailSender"`, `"MailSenderRemote"` nor `"Smtp"` key, no relay `"MailSender": true` (it is `"MailRelay"`), no
    reference to CK.AppIdentity.MailSender.* or CK.IO.MailSender; a mail branding provider of its own implements
    `GetBranding( ILocalParty )` (U38).
39. No family feature driver, `IAuthCenterSchemeConfiguration` nor `"AuthCenterOidc"`/`"AuthCenterPasskey"` key is left;
    every AuthCenter references the families of its login methods and lists the options that it uses: "Password",
    "Passkey", "Oidc", "Weak", "PasswordLost", "UserInvitation" (U39).
40. The payload of every "Oidc" login provider implements `IOidcLoginPayload` (U40).
41. Every builder or test project whose App has the Cris channel references CK.AppIdentity.Cris.Engine (directly or
    through a testing package), and every remote of such an App has a frontier, usually `"AppIdentity": { "Defaults": {
    "CrisChannel": { "Frontier": { "Types": [ "AllExchangeable" ] } } } }` in the defaults of the Apps, and no
    `"CrisChannel"` has a `"Filter"` (U41).
42. No `TypeScriptAspectConfiguration`, `TypeScriptBinPathAspectConfiguration`, `PascalCase`, `DeferFileSave` nor
    CK.Cris.TypeScript reference is left; a test that generates TypeScript declares its client and sets the keys of
    the client's model on the section that `EnsureTypeScriptConfigurationAspect` returns; a TypeScript code generator
    reads `Configuration`; a global generator is added by an engine handler; a TypeScript attribute implementation has
    no constructor and carries `[ReaDI]` when it is a package specialization or an extension (U42).
43. Every client that sends commands (every TypeScript client of an App that has the TypeScript of the commands) has a
    `"Cris": { "Frontier": { "Types": [ ... ] } }` (`EnsureCrisFrontier` in a
    test), no `"TypeFilterName"` is left in a "TypeScript" section, and the raw requests to "/.cris" name the filter of
    their client, `"Client:{Name}"` (U43).
44. No `RegisterPocoType` is left (an `[AlsoRegisterType<T>]` registers a Poco type) and every `[RegisterTypeScriptType]` is
    the generic `[RegisterTypeScriptType<T>]` (U44).
45. Every Angular package is an `[NgPackage]` and every client declares the features of the spaces of its `"Types"` (U45).
46. No client feature, service, real object, party feature or Poco type is in the `"Types"` of a client, no service, real
    object or Poco type in its `"ExcludedTypes"`, no `"Types"` in its "TypeScript" section (U46).
