Class {
	#name : 'AcQuantityChange',
	#superclass : 'Object',
	#instVars : [
		'original',
		'reopened',
		'reasons'
	],
	#category : 'Aconcagua-UnitAudit',
	#package : 'Aconcagua-UnitAudit'
}

{ #category : 'testing' }
AcQuantityChange >> compare: a with: b in: audit [
	original := a.
	reopened := b.
	reasons := OrderedCollection new.
	[ a = b ifFalse: [ reasons add: 'Quantity equality' ].
	((audit recognizes: a unit) and: [ a unit ~~ b unit ]) ifTrue: [
		reasons add: 'Catalog identity' ].
	(a unit isKindOf: DerivedUnit) ifTrue: [
		self comparePartsIn: audit ] ] on: Error do: [ :error | reasons add: error description ]
]

{ #category : 'private' }
AcQuantityChange >> comparePartsIn: audit [
	| other |
	other := reopened unit.
	(other isKindOf: DerivedUnit) ifFalse: [ reasons add: 'No longer composite'. ^ self ].
	original unit units size = other units size ifFalse: [ reasons add: 'Component count' ].
	original unit withUnitsAndExponentsDo: [ :unit :power |
		| found |
		found := other units anySatisfy: [ :candidate |
			(audit recognizes: unit) ifTrue: [ candidate == unit ] ifFalse: [ candidate = unit ] ].
		found
			ifFalse: [ reasons add: 'Component mismatch: ', unit printString ]
			ifTrue: [ (other occurrencesOf: unit) = power ifFalse: [
				reasons add: 'Exponent: ', unit printString ] ] ]
]

{ #category : 'inspecting' }
AcQuantityChange >> comparisonFor: aView [
	<gtView>
	^ aView columnedList title: 'Compare'; priority: 1;
		items: [ { 'Original' -> original. 'Restored' -> reopened.
			'Original unit' -> original unit. 'Restored unit' -> reopened unit.
			'Reasons' -> reasons } ];
		column: 'Evidence' text: #key;
		column: 'Object' text: [ :row | self describe: row value ];
		send: #value
]

{ #category : 'printing' }
AcQuantityChange >> describe: object [
	^ [ object printString ] on: Error do: [ :error |
		(object isKindOf: Quantity) ifTrue: [
			^ object numericalValue printString, ' ', (AcUnitUse of: object unit) symbol ].
		(object isKindOf: Unit) ifTrue: [ ^ (AcUnitUse of: object) symbol ].
		object class name asString ]
]

{ #category : 'accessing' }
AcQuantityChange >> original [
	^ original
]

{ #category : 'accessing' }
AcQuantityChange >> reasons [
	^ reasons
]

{ #category : 'accessing' }
AcQuantityChange >> reopened [
	^ reopened
]
