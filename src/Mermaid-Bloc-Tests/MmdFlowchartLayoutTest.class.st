"
I test MmdFlowchartLayout on parsed flowcharts whose nodes are all 80@40, with no Bloc element involved.
"
Class {
	#name : 'MmdFlowchartLayoutTest',
	#superclass : 'TestCase',
	#category : 'Mermaid-Bloc-Tests',
	#package : 'Mermaid-Bloc-Tests'
}

{ #category : 'helpers' }
MmdFlowchartLayoutTest >> assertNoOverlapIn: aLayout ids: aCollection [

	aCollection do: [ :a |
			aCollection do: [ :b |
				a = b ifFalse: [
					self deny: ((aLayout boundsOfNode: a) intersects: (aLayout boundsOfNode: b)) description: a , ' overlaps ' , b ] ] ]
]

{ #category : 'helpers' }
MmdFlowchartLayoutTest >> layout: aString [

	| flowchart extents |
	flowchart := MmdFlowchart parse: aString.
	extents := Dictionary new.
	flowchart nodes do: [ :each | extents at: each id put: 80 @ 40 ].
	^ MmdFlowchartLayout new
		  flowchart: flowchart;
		  nodeExtents: extents;
		  layout;
		  yourself
]

{ #category : 'tests' }
MmdFlowchartLayoutTest >> testCycles [
	"A cycle is laid out as if its closing link were reversed: each node gets its own rank."

	| layout ys |
	layout := self layout: 'flowchart TD
    A --> B --> C --> A'.
	ys := #( 'A' 'B' 'C' ) collect: [ :each | (layout centerOf: each) y ].
	self assert: ys asSet size equals: 3.
	self assert: (ys at: 1) < (ys at: 2)
]

{ #category : 'tests' }
MmdFlowchartLayoutTest >> testDrawingStartsAtOrigin [

	| layout |
	layout := self layout: 'flowchart BT
    A --> B & C'.
	self assert: layout bounds origin equals: 0 @ 0.
	self assert: (layout boundsOfNode: 'A') bottom <= layout bounds bottom
]

{ #category : 'tests' }
MmdFlowchartLayoutTest >> testLinksToSubgraphsEndOnTheirBox [

	| layout flowchart box toBox fromBox |
	layout := self layout: 'flowchart TD
    A --> group --> B
    subgraph group
      C --> D
    end'.
	flowchart := layout flowchart.
	box := layout boundsOfSubgraph: (flowchart subgraphWithId: 'group' ifAbsent: [ nil ]).
	toBox := layout routeOf: flowchart links first.
	fromBox := layout routeOf: flowchart links second.
	self assert: (toBox last y closeTo: box top precision: 0.01).
	self assert: (fromBox first y closeTo: box bottom precision: 0.01).
	self assert: (layout centerOf: 'A') y < box top.
	self assert: (layout centerOf: 'B') y > box bottom
]

{ #category : 'tests' }
MmdFlowchartLayoutTest >> testLongerLinksSpanMoreRanks [

	| layout |
	layout := self layout: 'flowchart TD
    A --> B
    A ---> C'.
	self assert: (layout centerOf: 'C') y > (layout centerOf: 'B') y
]

{ #category : 'tests' }
MmdFlowchartLayoutTest >> testLoop [

	| layout route |
	layout := self layout: 'flowchart TD
    A --> A'.
	route := layout routeOf: layout flowchart links first.
	self assert: route size equals: 4.
	self assert: route first x equals: (layout boundsOfNode: 'A') right
]

{ #category : 'tests' }
MmdFlowchartLayoutTest >> testOtherDirections [

	| layout |
	layout := self layout: 'flowchart LR
    A --> B'.
	self assert: (layout centerOf: 'A') x < (layout centerOf: 'B') x.
	layout := self layout: 'flowchart RL
    A --> B'.
	self assert: (layout centerOf: 'A') x > (layout centerOf: 'B') x.
	layout := self layout: 'flowchart BT
    A --> B'.
	self assert: (layout centerOf: 'A') y > (layout centerOf: 'B') y
]

{ #category : 'tests' }
MmdFlowchartLayoutTest >> testRoutesStartAndEndOnTheNodes [

	| layout link route |
	layout := self layout: 'flowchart TD
    A --> B
    A --> C --> D
    A --> D'.
	link := layout flowchart links last.
	route := layout routeOf: link.
	self assert: route size > 2.
	self assert: (((layout boundsOfNode: 'A') expandBy: 0.01) containsPoint: route first).
	self assert: (((layout boundsOfNode: 'D') expandBy: 0.01) containsPoint: route last).
	self deny: (((layout boundsOfNode: 'A') insetBy: 1) containsPoint: route first)
]

{ #category : 'tests' }
MmdFlowchartLayoutTest >> testSiblingsDoNotOverlap [

	| layout |
	layout := self layout: 'flowchart TD
    A --> B & C & D
    B & C & D --> E'.
	self assert: (layout centerOf: 'B') y equals: (layout centerOf: 'C') y.
	self assertNoOverlapIn: layout ids: #( 'A' 'B' 'C' 'D' 'E' )
]

{ #category : 'tests' }
MmdFlowchartLayoutTest >> testSubgraphBoxesHoldTheirNodes [

	| layout flowchart box |
	layout := self layout: 'flowchart TD
    A --> B & C & D & E
    subgraph group
      B
      D
    end'.
	flowchart := layout flowchart.
	box := layout boundsOfSubgraph: flowchart subgraphs first.
	self assert: (box containsRect: (layout boundsOfNode: 'B')).
	self assert: (box containsRect: (layout boundsOfNode: 'D')).
	#( 'A' 'C' 'E' ) do: [ :each | self deny: (box intersects: (layout boundsOfNode: each)) ]
]

{ #category : 'tests' }
MmdFlowchartLayoutTest >> testTopDownGoesDown [

	| layout |
	layout := self layout: 'flowchart TD
    A --> B --> C'.
	self assert: (layout centerOf: 'A') y < (layout centerOf: 'B') y.
	self assert: (layout centerOf: 'B') y < (layout centerOf: 'C') y.
	self assert: (layout centerOf: 'A') x equals: (layout centerOf: 'C') x
]
