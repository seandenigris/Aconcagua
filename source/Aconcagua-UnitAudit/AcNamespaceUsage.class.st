Class {
	#name : 'AcNamespaceUsage',
	#superclass : 'Object',
	#instVars : [
		'namespace',
		'registrations',
		'owners',
		'usage',
		'entries',
		'isRoot'
	],
	#category : 'Aconcagua-UnitAudit',
	#package : 'Aconcagua-UnitAudit'
}

{ #category : 'inspecting' }
AcNamespaceUsage >> componentsFor: aView [
	<gtView>
	^ usage componentsFor: aView
]

{ #category : 'accessing' }
AcNamespaceUsage >> compositeCount [
	^ usage compositeCount
]

{ #category : 'accessing' }
AcNamespaceUsage >> directCount [
	^ usage directCount
]

{ #category : 'initialization' }
AcNamespaceUsage >> examine: aNamespace in: anAudit [
	"Discovery does not register a catalog or change the audit's identity rules."
	namespace := aNamespace.
	owners := IdentitySet new.
	isRoot := false.
	registrations := (anAudit catalogs select: [ :catalog | catalog namespace == namespace ])
		collect: [ :catalog | catalog name asString ].
	entries := OrderedCollection new.
	namespace names sorted do: [ :name |
		| value |
		value := namespace >> name.
		(value class includesBehavior: Unit) ifTrue: [ entries add: name -> value ] ].
	usage := AcCatalogUsage new audit: anAudit name: self registration namespace: namespace entries: entries
]

{ #category : 'printing' }
AcNamespaceUsage >> label [
	isRoot ifTrue: [ ^ 'Audit root' ].
	^ ', ' join: (self owners collect: [ :owner | self ownerLabel: owner ]) asSet asArray sorted
]

{ #category : 'accessing' }
AcNamespaceUsage >> namespace [
	^ namespace
]

{ #category : 'inspecting' }
AcNamespaceUsage >> namespaceFor: aView [
	<gtView>
	^ aView list title: 'Namespace'; priority: 5; items: [ { namespace } ]
]

{ #category : 'testing' }
AcNamespaceUsage >> needsReview [
	^ registrations isEmpty and: [ entries notEmpty ]
]

{ #category : 'printing' }
AcNamespaceUsage >> ownerLabel: owner [
	(owner isKindOf: Association) ifTrue: [
		| key |
		key := owner key.
		(key isString or: [ key isBehavior ]) ifTrue: [ ^ key printString ] ].
	^ owner class name asString
]

{ #category : 'accessing' }
AcNamespaceUsage >> owners [
	^ owners asArray
]

{ #category : 'inspecting' }
AcNamespaceUsage >> ownersFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Owners'; priority: 2;
		items: [ self owners ];
		column: 'Held by' text: [ :owner | self ownerLabel: owner ];
		column: 'Owner class' text: [ :owner | owner class name ]
]

{ #category : 'printing' }
AcNamespaceUsage >> printOn: aStream [
	aStream nextPutAll: self label; nextPutAll: '   '; nextPutAll: self registration;
		nextPutAll: '   Units: '; print: self unitCount
]

{ #category : 'accessing' }
AcNamespaceUsage >> priority [
	self needsReview ifTrue: [ ^ 1 ].
	^ entries ifEmpty: [ 3 ] ifNotEmpty: [ 2 ]
]

{ #category : 'accessing' }
AcNamespaceUsage >> quantities [
	^ usage quantities
]

{ #category : 'inspecting' }
AcNamespaceUsage >> quantitiesFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Quantities'; priority: 4;
		items: [ self quantities ];
		column: 'Amount' text: [ :q | q numericalValue printString ];
		column: 'Unit' text: [ :q | (AcUnitUse of: q unit) symbol ]
]

{ #category : 'accessing' }
AcNamespaceUsage >> reachedFrom: anObject [
	anObject ifNil: [ isRoot := true ] ifNotNil: [ owners add: anObject ]
]

{ #category : 'accessing' }
AcNamespaceUsage >> registration [
	^ registrations ifEmpty: [ 'Unregistered' ] ifNotEmpty: [ ', ' join: registrations ]
]

{ #category : 'accessing' }
AcNamespaceUsage >> unitCount [
	^ (entries collect: #value) asIdentitySet size
]

{ #category : 'inspecting' }
AcNamespaceUsage >> unitsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Units'; priority: 1;
		items: [ entries ];
		column: 'Binding' text: [ :b | b key asString ];
		column: 'Unit' text: [ :b | (AcUnitUse of: b value) symbol ];
		column: 'Direct' text: [ :b | (usage direct select: [ :use | use unit == b value ])
			in: [ :uses | (uses sum: #count ifEmpty: [ 0 ]) asString ] ] width: 75;
		column: 'In composites' text: [ :b | (usage compositeCountFor: b value) asString ] width: 115;
		send: #value
]
