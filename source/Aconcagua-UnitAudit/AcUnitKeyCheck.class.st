Class {
	#name : 'AcUnitKeyCheck',
	#superclass : 'Object',
	#instVars : [
		'dictionary',
		'key',
		'stored',
		'found',
		'status',
		'failure'
	],
	#category : 'Aconcagua-UnitAudit',
	#package : 'Aconcagua-UnitAudit'
}

{ #category : 'creation' }
AcUnitKeyCheck class >> in: aDictionary key: aKey value: aValue [
	^ self new check: aDictionary key: aKey value: aValue
]

{ #category : 'auditing' }
AcUnitKeyCheck >> check: aDictionary key: aKey value: aValue [
	dictionary := aDictionary.
	key := aKey.
	stored := aValue.
	[ found := dictionary at: key ifAbsent: [ status := 'Key not found'. ^ self ].
	status := found == stored ifTrue: [ 'Found' ] ifFalse: [ 'Different value' ] ]
		on: Error do: [ :error | status := 'Lookup error'. failure := error description ]
]

{ #category : 'accessing' }
AcUnitKeyCheck >> dictionary [
	^ dictionary
]

{ #category : 'inspecting' }
AcUnitKeyCheck >> evidenceFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Lookup';
		priority: 1;
		items: [ | rows |
			rows := { 'Dictionary' -> dictionary. 'Key' -> key. 'Stored value' -> stored } asOrderedCollection.
			failure ifNotNil: [ rows add: 'Error' -> failure ].
			(#('Found' 'Different value') includes: status) ifTrue: [ rows add: 'Lookup returned' -> found ].
			rows ];
		column: 'Evidence' text: #key;
		column: 'Object' text: [ :row | row value class name ];
		send: #value
]

{ #category : 'accessing' }
AcUnitKeyCheck >> key [
	^ key
]

{ #category : 'accessing' }
AcUnitKeyCheck >> passed [
	^ status = 'Found'
]

{ #category : 'printing' }
AcUnitKeyCheck >> printOn: aStream [
	aStream nextPutAll: status; nextPutAll: '  '; print: key
]

{ #category : 'accessing' }
AcUnitKeyCheck >> status [
	^ status
]
