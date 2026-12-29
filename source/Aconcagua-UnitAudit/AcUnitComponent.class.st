Class {
	#name : 'AcUnitComponent',
	#superclass : 'AcUnitUse',
	#instVars : [
		'parent',
		'exponent'
	],
	#category : 'Aconcagua-UnitAudit',
	#package : 'Aconcagua-UnitAudit'
}

{ #category : 'accessing' }
AcUnitComponent >> belongsTo: aUse exponent: aNumber [
	parent := aUse.
	exponent := aNumber.
	quantities := parent quantities
]

{ #category : 'inspecting' }
AcUnitComponent >> compositionFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Composition'; priority: 0;
		items: [ { 'Composite' -> parent. 'Component' -> unit. 'Exponent' -> exponent.
			'Quantities' -> self quantities } ];
		column: 'Role' text: #key;
		column: 'Object' text: [ :row | row key = 'Quantities' ifTrue: [ self count asString ] ifFalse: [ row value printString ] ];
		send: #value
]

{ #category : 'accessing' }
AcUnitComponent >> exponent [
	^ exponent
]

{ #category : 'accessing' }
AcUnitComponent >> parent [
	^ parent
]
