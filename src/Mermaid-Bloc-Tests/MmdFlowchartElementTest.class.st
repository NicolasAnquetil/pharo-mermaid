"
I test MmdFlowchartElement: that it builds and draws flowcharts of every shape and link, and reads the styles of their nodes.
"
Class {
	#name : 'MmdFlowchartElementTest',
	#superclass : 'TestCase',
	#category : 'Mermaid-Bloc-Tests',
	#package : 'Mermaid-Bloc-Tests'
}

{ #category : 'helpers' }
MmdFlowchartElementTest >> elementFor: aString [

	^ (MmdFlowchart parse: aString) asElement
]

{ #category : 'tests' }
MmdFlowchartElementTest >> testBorderFromStyle [

	| border |
	border := MmdFlowchartElement new borderFor: (Dictionary new
			           at: 'stroke' put: '#f00';
			           at: 'stroke-width' put: '4px';
			           at: 'stroke-dasharray' put: '5 5';
			           yourself).
	self assert: border paint color equals: Color red.
	self assert: border width equals: 4.
	self assert: border style dashArray asArray equals: #( 5 5 )
]

{ #category : 'tests' }
MmdFlowchartElementTest >> testColors [

	| element |
	element := MmdFlowchartElement new.
	self assert: (element colorFrom: '#f00') equals: Color red.
	self assert: (element colorFrom: '#FF0000') equals: Color red.
	self assert: (element colorFrom: 'rgb(255, 0, 0)') equals: Color red.
	self assert: ((element colorFrom: 'rgba(255,0,0,0.5)') alpha closeTo: 0.5 precision: 0.01).
	self assert: (element colorFrom: 'Red') equals: Color red.
	self assert: (element colorFrom: 'none') equals: Color transparent.
	self assert: (element colorFrom: 'not a color') isNil
]

{ #category : 'tests' }
MmdFlowchartElementTest >> testDrawsEveryShapeAndLink [

	| element form |
	element := self elementFor: 'flowchart LR
    a[rectangle] --> b(rounded) --- c([stadium]) -.-> d[[subroutine]] -.- e[(cylinder)]
    e ==> f((circle)) === g(((double))) ~~~ h>asymmetric] --o i{diamond} --x j{{hexagon}}
    j <--> k[/parallelogram/] o--o l[\alt\] x--x m[/trapezoid\] -->|label| n[\trapezoid alt/]
    n -- text --> n
    subgraph group [A group]
      subgraph inner
        a
      end
      b
    end'.
	element forceLayout.
	self assert: element extent equals: element drawingExtent.
	form := element asForm.
	self assert: (form extent - element extent) abs < (1 @ 1)
]

{ #category : 'tests' }
MmdFlowchartElementTest >> testEmptyFlowchart [

	| element |
	element := self elementFor: 'flowchart TD'.
	element forceLayout.
	self assert: element extent equals: 0 @ 0
]

{ #category : 'tests' }
MmdFlowchartElementTest >> testLinesOfText [

	self
		assert: (MmdFlowchartElement new linesOf: 'one<br>two<br/>three<BR />four <b>bold</b> #quot;quoted#quot;')
		equals: #( 'one' 'two' 'three' 'four bold "quoted"' )
]

{ #category : 'tests' }
MmdFlowchartElementTest >> testNodesHoldTheirLabel [

	| element |
	element := self elementFor: 'flowchart TD
    A[A rather long label] --> B{?}'.
	self assert: (element flowchartLayout boundsOfNode: 'A') width > (element flowchartLayout boundsOfNode: 'B') width.
	self assert: (element flowchartLayout boundsOfNode: 'B') width equals: (element flowchartLayout boundsOfNode: 'B') height
]

{ #category : 'tests' }
MmdFlowchartElementTest >> testSmoothCurveGoesThroughItsPoints [

	| points curve |
	points := {
		          (0 @ 0).
		          (50 @ 40).
		          (0 @ 80).
		          (30 @ 120) }.
	curve := MmdFlowchartElement new smooth: points.
	points do: [ :each | self assert: (curve anySatisfy: [ :point | (point distanceTo: each) < 0.001 ]) ].
	self assert: curve first equals: points first.
	self assert: curve last equals: points last
]
