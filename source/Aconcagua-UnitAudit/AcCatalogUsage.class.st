Class {
	#name : 'AcCatalogUsage',
	#superclass : 'Object',
	#instVars : [
		'audit',
		'name',
		'namespace',
		'entries',
		'owners',
		'provider',
		'registration'
	],
	#category : 'Aconcagua-UnitAudit',
	#package : 'Aconcagua-UnitAudit'
}

{ #category : 'initialization' }
AcCatalogUsage >> audit: anAudit name: aName namespace: aNamespace entries: associations [
	audit := anAudit.
	name := aName.
	namespace := aNamespace.
	entries := associations.
	owners := IdentitySet new
]

{ #category : 'accessing' }
AcCatalogUsage >> components [
	^ audit components select: [ :c | self includesUnit: c unit ]
]

{ #category : 'inspecting' }
AcCatalogUsage >> componentsFor: aView [
	<gtView>
	^ audit showComponents: self components on: aView
]

{ #category : 'accessing' }
AcCatalogUsage >> compositeCount [
	^ self composites sum: #count ifEmpty: [ 0 ]
]

{ #category : 'accessing' }
AcCatalogUsage >> compositeCountFor: aUnit [
	^ (self components select: [ :part | part unit == aUnit ]) sum: #count ifEmpty: [ 0 ]
]

{ #category : 'accessing' }
AcCatalogUsage >> composites [
	^ (self components collect: #parent) asIdentitySet asArray
]

{ #category : 'accessing' }
AcCatalogUsage >> definition [
	| rows |
	rows := OrderedCollection new.
	provider ifNotNil: [ rows add: 'Provider' -> provider ].
	rows add: 'Namespace' -> namespace.
	registration ifNotNil: [ rows add: 'Registration' -> registration ].
	^ rows
]

{ #category : 'inspecting' }
AcCatalogUsage >> definitionFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Definition'; priority: 1.5;
		items: [ self definition ];
		column: 'Role' text: #key width: 125;
		column: (registration ifNil: [ 'Supplied directly' ] ifNotNil: [ 'Object' ])
			text: [ :row |
				row key = 'Registration' ifTrue: [ row value printString ] ifFalse: [
					row key = 'Provider' ifTrue: [ self providerLabel ] ifFalse: [
						row value class name asString, ' (', entries size asString, (entries size = 1 ifTrue: [ ' binding)' ] ifFalse: [ ' bindings)' ]) ] ] ];
		send: #value
]

{ #category : 'accessing' }
AcCatalogUsage >> direct [
	^ audit units select: [ :use | self includesUnit: use unit ]
]

{ #category : 'accessing' }
AcCatalogUsage >> directCount [
	^ self direct sum: #count ifEmpty: [ 0 ]
]

{ #category : 'testing' }
AcCatalogUsage >> includesUnit: aUnit [
	^ entries anySatisfy: [ :b | b value == aUnit ]
]

{ #category : 'accessing' }
AcCatalogUsage >> name [
	^ name
]

{ #category : 'accessing' }
AcCatalogUsage >> namespace [
	^ namespace
]

{ #category : 'inspecting' }
AcCatalogUsage >> ownersFor: aView [
	<gtView>
	^ aView list title: 'Namespace owners'; priority: 3; items: [ owners asArray ]
]

{ #category : 'printing' }
AcCatalogUsage >> printOn: aStream [
	aStream nextPutAll: name asString; nextPutAll: '   '; print: self quantities size;
		nextPutAll: ' quantities   Namespace in data: '; nextPutAll: self reachability
]

{ #category : 'accessing' }
AcCatalogUsage >> provider [
	^ provider
]

{ #category : 'accessing' }
AcCatalogUsage >> provider: anObject [
	provider := anObject
]

{ #category : 'printing' }
AcCatalogUsage >> providerLabel [
	provider ifNil: [ ^ 'Run a new audit' ].
	^ provider isBehavior ifTrue: [ provider name asString ] ifFalse: [ provider class name asString ]
]

{ #category : 'accessing' }
AcCatalogUsage >> quantities [
	^ ((self direct, self composites) asIdentitySet asArray flatCollect: [ :use | use quantities asArray ])
]

{ #category : 'inspecting' }
AcCatalogUsage >> quantitiesFor: aView [
	<gtView>
	^ aView list title: 'Quantities'; priority: 4; items: [ self quantities ]
]

{ #category : 'accessing' }
AcCatalogUsage >> reachability [
	^ self reachable ifTrue: [ 'Yes' ] ifFalse: [ 'No' ]
]

{ #category : 'testing' }
AcCatalogUsage >> reachable [
	^ owners notEmpty
]

{ #category : 'accessing' }
AcCatalogUsage >> reachedFrom: owner [
	owners add: owner
]

{ #category : 'accessing' }
AcCatalogUsage >> registration [
	^ registration
]

{ #category : 'accessing' }
AcCatalogUsage >> registration: aCompiledMethod [
	registration := aCompiledMethod
]

{ #category : 'testing' }
AcCatalogUsage >> roundTrip [
	^ AcUnitRoundTrip new check: self quantities against: audit
]

{ #category : 'inspecting' }
AcCatalogUsage >> usageFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Usage'; priority: 1;
		items: [ entries sorted: [ :a :b | a key <= b key ] ];
		column: 'Catalog unit' text: #key;
		column: 'Direct' text: [ :b | (audit countFor: b value) asString ] width: 90;
		column: 'In composites' text: [ :b | (self compositeCountFor: b value) asString ] width: 120;
		send: #value;
		actionButtonLabel: 'Test ', self quantities size asString, ' quantities'
			tooltip: 'Round-trip distinct quantities using this catalog. No backup is written.'
			action: [ :button | button phlow spawnObject: self roundTrip ]
]
