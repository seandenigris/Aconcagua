Class {
	#name : 'AcUnitUse',
	#superclass : 'Object',
	#instVars : [
		'unit',
		'quantities',
		'matches',
		'candidates'
	],
	#category : 'Aconcagua-UnitAudit',
	#package : 'Aconcagua-UnitAudit'
}

{ #category : 'creation' }
AcUnitUse class >> of: aUnit [
	^ self new initializeFor: aUnit
]

{ #category : 'auditing' }
AcUnitUse >> add: aQuantity [
	quantities add: aQuantity
]

{ #category : 'auditing' }
AcUnitUse >> compareWith: bindings [
	matches := bindings select: [ :binding | binding value == unit ].
	candidates := OrderedCollection new.
	(matches isEmpty and: [ unit notNil ]) ifTrue: [
		| symbol |
		symbol := self symbol.
		candidates := bindings select: [ :binding |
			[ binding value symbol asString = symbol ] on: Error do: [ :error | false ] ] ]
]

{ #category : 'private' }
AcUnitUse >> componentDescription [
	"Keep the evidence readable when a derived unit cannot format itself."
	| parts |
	parts := OrderedCollection new.
	[ unit withUnitsAndExponentsDo: [ :part :power |
		parts add: part symbol asString, '^', power asString ] ]
		on: Error do: [ :error | ^ unit class name asString ].
	^ ' · ' join: parts
]

{ #category : 'accessing' }
AcUnitUse >> count [
	^ quantities size
]

{ #category : 'inspecting' }
AcUnitUse >> evidenceFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Identity';
		priority: 1;
		items: [ { 'Unit in data' -> unit. 'Quantities' -> quantities },
			(matches collect: [ :b | ('Same object   ', b key) -> b value ]) asArray,
			(candidates collect: [ :b | ('Same symbol only   ', b key) -> b value ]) asArray ];
		column: 'Evidence' text: #key;
		column: 'Object' text: [ :row | row key = 'Quantities'
			ifTrue: [ self count asString ] ifFalse: [ row value printString ] ];
		send: #value
]

{ #category : 'initialization' }
AcUnitUse >> initializeFor: aUnit [
	unit := aUnit.
	quantities := OrderedCollection new
]

{ #category : 'accessing' }
AcUnitUse >> isCatalogUnit [
	^ matches notEmpty
]

{ #category : 'accessing' }
AcUnitUse >> names [
	^ ', ' join: ((matches, candidates) collect: #key)
]

{ #category : 'accessing' }
AcUnitUse >> needsReview [
	^ unit isNil or: [ matches size > 1 or: [ candidates notEmpty ] ]
]

{ #category : 'printing' }
AcUnitUse >> printOn: aStream [
	aStream nextPutAll: self symbol; nextPutAll: '  '; nextPutAll: self status;
		nextPutAll: '  '; nextPutAll: self names
]

{ #category : 'accessing' }
AcUnitUse >> quantities [
	^ quantities
]

{ #category : 'inspecting' }
AcUnitUse >> quantitiesFor: aView [
	<gtView>
	^ aView list
		title: 'Quantities';
		priority: 2;
		items: [ quantities ]
]

{ #category : 'accessing' }
AcUnitUse >> status [
	unit ifNil: [ ^ 'Missing unit' ].
	matches size > 1 ifTrue: [ ^ 'Multiple names' ].
	self isCatalogUnit ifTrue: [ ^ 'Same object' ].
	candidates notEmpty ifTrue: [ ^ 'Symbol only' ].
	^ 'Outside catalogs'
]

{ #category : 'accessing' }
AcUnitUse >> symbol [
	^ [ unit symbol asString ] on: Error do: [ :error |
		(unit isKindOf: DerivedUnit)
			ifTrue: [ self componentDescription ]
			ifFalse: [ unit class name asString ] ]
]

{ #category : 'accessing' }
AcUnitUse >> unit [
	^ unit
]
