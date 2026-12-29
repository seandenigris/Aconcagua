Class {
	#name : 'AcUnitAudit',
	#superclass : 'Object',
	#instVars : [
		'root',
		'uses',
		'checks',
		'bindings',
		'expected',
		'catalogs',
		'components',
		'namespaceUses'
	],
	#category : 'Aconcagua-UnitAudit',
	#package : 'Aconcagua-UnitAudit'
}

{ #category : 'examples' }
AcUnitAudit class >> exampleBrokenLookup [
	<gtExample>
	"Damage only this disposable index by moving its key without rehashing."
	| token index key association audit |
	token := UnitOfAccount on: 'Token' symbol: 't'.
	key := 1 * token.
	index := Dictionary new: 100.
	index at: key put: #deposit.
	association := index associationAt: key.
	(2 to: 100) detect: [ :n |
		association key: n * token.
		(index includesKey: association key) not ].
	audit := self on: index catalogs: Dictionary new.
	audit brokenLookups size should equal: 1.
	audit brokenLookups first dictionary should be: index.
	audit brokenLookups first status should equal: 'Key not found'.
	^ audit
]

{ #category : 'examples' }
AcUnitAudit class >> exampleSameSymbol [
	<gtExample>
	| token copy catalog audit |
	token := UnitOfAccount on: 'Token' symbol: 't'.
	copy := UnitOfAccount on: 'Token' symbol: 't'.
	catalog := Dictionary new at: #token put: token; yourself.
	audit := self
		on: { 2 * token. 3 * copy }
		catalogs: (Dictionary new at: #demo put: catalog; yourself).
	audit catalogUnits size should equal: 1.
	audit unitsToReview size should equal: 1.
	audit unitsToReview first unit should be: copy.
	audit unitsToReview first status should equal: 'Symbol only'.
	^ audit
]

{ #category : 'creation' }
AcUnitAudit class >> on: aRoot [
	"Associate registrations only with catalogs obtained from the registry."
	| audit |
	audit := self on: aRoot catalogs: AcUnitReference catalogs.
	(Pragma allNamed: #unitCatalog: in: AcUnitReference class) do: [ :pragma |
		(audit catalogNamed: pragma arguments first) registration: pragma method ].
	^ audit
]

{ #category : 'creation' }
AcUnitAudit class >> on: aRoot catalogs: aDictionary [
	"Map catalog keys to AC providers, namespaces or dictionaries of names to units."
	^ self new examine: aRoot catalogs: aDictionary
]

{ #category : 'private' }
AcUnitAudit >> auditOf: anotherRoot [
	"Keep the origin of each provider when inspecting a restored graph."
	| other |
	other := self class on: anotherRoot catalogs: self providers.
	catalogs do: [ :catalog |
		(other catalogNamed: catalog name) registration: catalog registration ].
	^ other
]

{ #category : 'accessing' }
AcUnitAudit >> bindings [
	^ bindings
]

{ #category : 'inspecting' }
AcUnitAudit >> bindingsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Bindings'; priority: 6;
		items: [ bindings sorted: [ :a :b | a key <= b key ] ];
		column: 'Catalog name' text: #key;
		column: 'Unit' text: [ :b | b value printString ];
		column: 'Direct' text: [ :b | (self countFor: b value) asString ];
		send: #value
]

{ #category : 'accessing' }
AcUnitAudit >> brokenLookups [
	^ checks reject: #passed
]

{ #category : 'accessing' }
AcUnitAudit >> catalogNamed: aName [
	^ catalogs detect: [ :catalog | catalog name = aName ]
]

{ #category : 'accessing' }
AcUnitAudit >> catalogUnits [
	^ self units select: #isCatalogUnit
]

{ #category : 'accessing' }
AcUnitAudit >> catalogs [
	^ catalogs asArray sorted: [ :a :b | a name asString <= b name asString ]
]

{ #category : 'inspecting' }
AcUnitAudit >> catalogsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Catalogs'; priority: 3;
		items: [ self catalogs ];
		column: 'Catalog' text: [ :c | c name asString ];
		column: 'Provider' text: #providerLabel width: 180;
		column: 'Namespace in data' text: #reachability;
		column: 'Direct' text: [ :c | c directCount asString ] width: 75;
		column: 'In composites' text: [ :c | c compositeCount asString ] width: 115;
		column: 'Total' text: [ :c | c quantities size asString ] width: 65
]

{ #category : 'accessing' }
AcUnitAudit >> checks [
	^ checks
]

{ #category : 'accessing' }
AcUnitAudit >> components [
	^ components asArray
]

{ #category : 'inspecting' }
AcUnitAudit >> componentsFor: aView [
	<gtView>
	^ self showComponents: self components on: aView
]

{ #category : 'accessing' }
AcUnitAudit >> countFor: unit [
	^ uses at: unit ifPresent: [ :use | use count ] ifAbsent: [ 0 ]
]

{ #category : 'auditing' }
AcUnitAudit >> examine: aRoot catalogs: providers [
	root := aRoot.
	uses := IdentityDictionary new.
	checks := OrderedCollection new.
	bindings := OrderedCollection new.
	expected := IdentitySet new.
	catalogs := OrderedCollection new.
	components := OrderedCollection new.
	providers keysAndValuesDo: [ :name :provider |
		self index: provider named: name ].
	self visitGraph.
	uses valuesDo: [ :use |
		use compareWith: bindings.
		(use unit isKindOf: DerivedUnit) ifTrue: [
			use unit withUnitsAndExponentsDo: [ :part :power |
				| component |
				component := AcUnitComponent of: part.
				component belongsTo: use exponent: power.
				component compareWith: bindings.
				components add: component ] ] ]
]

{ #category : 'private' }
AcUnitAudit >> examineObject: object [
	(object class includesBehavior: Quantity) ifTrue: [
		(uses at: object unit ifAbsentPut: [ AcUnitUse of: object unit ]) add: object ].
	(object class includesBehavior: Dictionary) ifTrue: [
		object keysAndValuesDo: [ :key :value |
			((key class includesBehavior: Quantity) or: [ key class includesBehavior: Unit ])
				ifTrue: [ checks add: (AcUnitKeyCheck in: object key: key value: value) ] ] ]
]

{ #category : 'expectations' }
AcUnitAudit >> expect: aUnit [
	"Optional. Require at least one quantity with this exact unit."
	expected add: aUnit
]

{ #category : 'private' }
AcUnitAudit >> follows: object [
	| type |
	object == Smalltalk globals ifTrue: [ ^ false ].
	object == Smalltalk ifTrue: [ ^ false ].
	type := object class.
	(type isMeta or: [ type isImmediateClass or: [ type isBits or: [ type isWeak ] ] ])
		ifTrue: [ ^ false ].
	^ #(Behavior CompiledCode BlockClosure Context Process)
		noneSatisfy: [ :name | type includesBehavior: (Smalltalk globals at: name) ]
]

{ #category : 'private' }
AcUnitAudit >> index: provider named: catalog [
	| namespace record entries |
	namespace := (provider respondsTo: #units)
		ifTrue: [ provider units ] ifFalse: [ provider ].
	entries := OrderedCollection new.
	record := [ :name :unit |
		entries add: (catalog asString, '/', name asString) -> unit ].
	(namespace isKindOf: Dictionary)
		ifTrue: [ namespace keysAndValuesDo: record ]
		ifFalse: [ namespace names do: [ :name | record value: name value: (namespace >> name) ] ].
	bindings addAll: entries.
	catalogs add: (AcCatalogUsage new audit: self name: catalog namespace: namespace entries: entries;
		provider: provider; yourself)
]

{ #category : 'private' }
AcUnitAudit >> labelFor: aDictionary [
	| index |
	index := checks findFirst: [ :each | each dictionary == aDictionary ].
	^ aDictionary class name asString, ' #', index asString
]

{ #category : 'inspecting' }
AcUnitAudit >> lookupsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Dictionary keys';
		priority: 3;
		items: [ self brokenLookups, (checks select: #passed) ];
		column: 'Result' text: #status width: 130;
		column: 'Key' text: [ :check | check key printString ];
		column: 'Dictionary' text: [ :check | self labelFor: check dictionary ]
]

{ #category : 'accessing' }
AcUnitAudit >> missingUnits [
	^ expected asArray reject: [ :each | uses includesKey: each ]
]

{ #category : 'accessing' }
AcUnitAudit >> namespaces [
	^ namespaceUses values asArray sorted: [ :a :b |
		a priority = b priority
			ifTrue: [ a label <= b label ]
			ifFalse: [ a priority < b priority ] ]
]

{ #category : 'inspecting' }
AcUnitAudit >> namespacesFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Namespaces'; priority: 3.5;
		items: [ self namespaces ];
		column: 'Registration' text: #registration;
		column: 'Held by' text: #label;
		column: 'Units' text: [ :row | row unitCount asString ] width: 55;
		column: 'Direct' text: [ :row | row directCount asString ] width: 60;
		column: 'In composites' text: [ :row | row compositeCount asString ] width: 110;
		column: 'Owners' text: [ :row | row owners size asString ] width: 68
]

{ #category : 'accessing' }
AcUnitAudit >> otherUnits [
	^ self units reject: #isCatalogUnit
]

{ #category : 'inspecting' }
AcUnitAudit >> overviewFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Overview';
		priority: 1;
		items: [ self summary ];
		column: 'Select a row to explore' text: #key;
		column: 'Count' text: [ :row | row value size asString ] width: 100;
		send: #value
]

{ #category : 'printing' }
AcUnitAudit >> printOn: aStream [
	aStream print: (uses values sum: #count ifEmpty: [ 0 ]);
		nextPutAll: ' quantities using '; print: uses size; nextPutAll: ' units'
]

{ #category : 'accessing' }
AcUnitAudit >> providers [
	| providers |
	providers := Dictionary new.
	catalogs do: [ :c | providers at: c name put: c provider ].
	^ providers
]

{ #category : 'accessing' }
AcUnitAudit >> quantities [
	^ self units flatCollect: [ :use | use quantities asArray ]
]

{ #category : 'testing' }
AcUnitAudit >> recognizes: aUnit [
	^ bindings anySatisfy: [ :b | b value == aUnit ]
]

{ #category : 'private' }
AcUnitAudit >> referencesOf: object do: visit [
	| type |
	type := object class.
	1 to: type instSize do: [ :i | visit value: (object instVarAt: i) ].
	(type isVariable and: [ type isPointers ]) ifTrue: [
		1 to: object basicSize do: [ :i | visit value: (object basicAt: i) ] ]
]

{ #category : 'accessing' }
AcUnitAudit >> root [
	^ root
]

{ #category : 'testing' }
AcUnitAudit >> roundTrip [
	^ AcUnitRoundTrip new check: self quantities against: self
]

{ #category : 'inspecting' }
AcUnitAudit >> roundTripFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Round trip'; priority: 5;
		items: [ self catalogs ];
		column: 'Select a catalog to test it separately' text: [ :c | c name asString ];
		column: 'Quantities' text: [ :c | c quantities size asString ] width: 110;
		actionButtonLabel: 'Test all quantities' tooltip: 'Round-trip every quantity in memory using Fuel'
			action: [ :button | button phlow spawnObject: self roundTrip ]
]

{ #category : 'inspecting' }
AcUnitAudit >> showComponents: rows on: aView [
	^ aView columnedList
		title: 'Components'; priority: 2.5;
		items: [ rows ];
		column: 'Unit' text: [ :c | c parent symbol ] width: 75;
		column: 'Part' text: #symbol width: 60;
		column: 'Power' text: [ :c | c exponent asString ] width: 65;
		column: 'Identity' text: #status;
		column: 'Catalog names' text: #names
]

{ #category : 'accessing' }
AcUnitAudit >> summary [
	^ {
		'Quantities' -> self quantities.
		'Distinct units' -> self units.
		'Exact catalog matches' -> self catalogUnits.
		'Other units' -> self otherUnits.
		'Names or symbols to review' -> self unitsToReview.
		'Components to review' -> (self components select: #needsReview).
		'Unregistered namespaces with units' -> self unregisteredUnitNamespaces.
		'Reachable catalog namespaces' -> (self catalogs select: #reachable).
		(expected isEmpty ifTrue: [ 'No expectations set' ] ifFalse: [ 'Expected units missing' ]) -> self missingUnits.
		'Dictionary keys checked' -> self checks.
		'Broken lookups' -> self brokenLookups }
]

{ #category : 'accessing' }
AcUnitAudit >> units [
	^ uses values asArray sorted: [ :a :b |
		a count = b count ifTrue: [ a symbol <= b symbol ] ifFalse: [ a count > b count ] ]
]

{ #category : 'inspecting' }
AcUnitAudit >> unitsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Units';
		priority: 2;
		items: [ self units ];
		column: 'Unit' text: #symbol width: 85;
		column: 'Quantities' text: [ :use | use count asString ] width: 100;
		column: 'Identity' text: #status;
		column: 'Catalog names' text: #names
]

{ #category : 'accessing' }
AcUnitAudit >> unitsToReview [
	^ self units select: #needsReview
]

{ #category : 'accessing' }
AcUnitAudit >> unregisteredUnitNamespaces [
	^ self namespaces select: #needsReview
]

{ #category : 'private' }
AcUnitAudit >> visitGraph [
	| seen pending byNamespace enqueue |
	namespaceUses := IdentityDictionary new.
	seen := IdentitySet new.
	pending := OrderedCollection new.
	byNamespace := IdentityDictionary new.
	catalogs do: [ :catalog |
		(byNamespace at: catalog namespace ifAbsentPut: [ OrderedCollection new ]) add: catalog ].
	enqueue := [ :each :owner |
		(each class includesBehavior: Namespace) ifTrue: [
			(namespaceUses at: each ifAbsentPut: [
				AcNamespaceUsage new examine: each in: self ]) reachedFrom: owner ].
		byNamespace at: each ifPresent: [ :found |
			found do: [ :catalog | catalog reachedFrom: (owner ifNil: [ root ]) ] ].
		((self follows: each) and: [ (seen includes: each) not ]) ifTrue: [
			seen add: each.
			pending addLast: each ] ].
	enqueue value: root value: nil.
	[ pending notEmpty ] whileTrue: [
		| object |
		object := pending removeLast.
		self examineObject: object.
		self referencesOf: object do: [ :each | enqueue value: each value: object ] ]
]
