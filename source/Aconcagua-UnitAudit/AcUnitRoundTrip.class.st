Class {
	#name : 'AcUnitRoundTrip',
	#superclass : 'Object',
	#instVars : [
		'source',
		'before',
		'after',
		'restored',
		'differences',
		'failure'
	],
	#category : 'Aconcagua-UnitAudit',
	#package : 'Aconcagua-UnitAudit'
}

{ #category : 'testing' }
AcUnitRoundTrip >> check: quantities against: audit [
	source := audit.
	before := quantities.
	differences := OrderedCollection new.
	before ifEmpty: [ ^ self ].
	[ | bytes |
	bytes := ByteArray new: 100 streamContents: [ :stream |
		FLSerializer new object: before; onStream: stream; serialize ].
	after := FLMaterializer new onStream: bytes readStream; materializeRoot.
	restored := AcUnitAudit on: after catalogs: audit providers.
	self compare ] on: Error do: [ :error | failure := error description ]
]

{ #category : 'private' }
AcUnitRoundTrip >> compare [
	before size = after size ifFalse: [ failure := 'Quantity count changed'. ^ self ].
	before with: after do: [ :a :b |
		| change |
		change := AcQuantityChange new compare: a with: b in: source.
		change reasons ifNotEmpty: [ differences add: change ] ]
]

{ #category : 'accessing' }
AcUnitRoundTrip >> differences [
	^ differences
]

{ #category : 'inspecting' }
AcUnitRoundTrip >> differencesFor: aView [
	<gtView>
	^ aView columnedList title: 'Differences'; priority: 2;
		items: [ differences ];
		column: 'Original' text: [ :change | change describe: change original ];
		column: 'Restored' text: [ :change | change describe: change reopened ];
		column: 'Changed' text: [ :change | ', ' join: change reasons ]
]

{ #category : 'accessing' }
AcUnitRoundTrip >> passed [
	^ failure isNil and: [ before notEmpty and: [ differences isEmpty and: [
		restored notNil and: [ restored brokenLookups isEmpty ] ] ] ]
]

{ #category : 'printing' }
AcUnitRoundTrip >> printOn: aStream [
	aStream nextPutAll: self status; nextPutAll: '   '; print: before size; nextPutAll: ' quantities'
]

{ #category : 'accessing' }
AcUnitRoundTrip >> restored [
	^ restored
]

{ #category : 'inspecting' }
AcUnitRoundTrip >> resultsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Results'; priority: 1;
		items: [ | rows |
			rows := { 'Original quantities' -> before. 'Differences' -> differences } asOrderedCollection.
			after ifNotNil: [ rows add: 'Restored quantities' -> after ].
			restored ifNotNil: [
				rows add: 'Broken lookups' -> restored brokenLookups.
				rows add: 'Restored audit' -> restored ].
			rows ];
		column: self status text: #key;
		column: 'Result' text: [ :row | row value == restored
			ifTrue: [ 'Inspect' ] ifFalse: [ row value size asString ] ];
		send: #value
]

{ #category : 'accessing' }
AcUnitRoundTrip >> status [
	failure ifNotNil: [ ^ 'Test failed: ', failure ].
	before ifEmpty: [ ^ 'No quantities to test' ].
	^ self passed ifTrue: [ 'Passed' ] ifFalse: [ 'Review differences and lookups' ]
]
