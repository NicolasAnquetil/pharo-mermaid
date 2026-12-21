"
I am an MmdDiagramElement: I draw an MmdFlowchart with Bloc, in the default Mermaid theme: its subgraphs as boxes with their title, its links with their heads and labels, and its nodes in their shapes and styles. MmdFlowchartLayout tells me where they go; I give it the extent of each node and label, which I measure first.

I am as large as the drawing and do not zoom: `MmdDiagram>>#openInSpace` shows me in a BlZoomAndPanElement.

```
(MmdFlowchartElement flowchart: (MmdFlowchart parse: 'flowchart LR
    A[Start] --> B{Is it?}
    B -->|Yes| C[OK]
    B -- No --> D[End]')) openInSpace.

MmdFlowchartElement openOn: 'graph TD
    A --> B'.
```

The styles of the nodes (`style`, `classDef`, `class`, `:::`) understand fill, stroke, stroke-width, stroke-dasharray and color, with colors written #rgb, #rrggbb, #rrggbbaa, rgb(), rgba() or by name.
"
Class {
	#name : 'MmdFlowchartElement',
	#superclass : 'MmdDiagramElement',
	#instVars : [
		'flowchart',
		'flowchartLayout'
	],
	#category : 'Mermaid-Bloc',
	#package : 'Mermaid-Bloc'
}

{ #category : 'instance creation' }
MmdFlowchartElement class >> diagramClass [

	^ MmdFlowchart
]

{ #category : 'examples' }
MmdFlowchartElement class >> example [

	<script>
	self openOn: 'flowchart TD
    A[Christmas] -->|Get money| B(Go shopping)
    B --> C{Let me think}
    C -->|One| D[Laptop]
    C -->|Two| E[iPhone]
    C -->|Three| F[fa:fa-car Car]
    D & E --> G([Happy])
    F -.-> H[(Garage)]
    G ==> I((Done))
    H --o I
    subgraph shop [The shop]
      D
      E
    end
    classDef warm fill:#fde,stroke:#c36,stroke-width:2px
    class F warm
    style I fill:#9f6,stroke:#333'
]

{ #category : 'instance creation' }
MmdFlowchartElement class >> flowchart: aFlowchart [

	^ self new flowchart: aFlowchart
]

{ #category : 'links' }
MmdFlowchartElement >> addHead: aSymbolOrNil at: aPoint from: anotherPoint width: aWidth [
	"Add the head of a link that ends at aPoint, coming from anotherPoint: an arrow, a circle or a cross."

	| direction normal length base |
	aSymbolOrNil ifNil: [ ^ self ].
	direction := aPoint - anotherPoint.
	direction r = 0 ifTrue: [ ^ self ].
	direction := direction normalized.
	normal := direction y negated @ direction x.
	aSymbolOrNil = #arrow ifTrue: [
			length := self headLengthFor: aWidth.
			base := aPoint - (direction * length).
			^ self addChild: (self
					   newPolygon: {
							   aPoint.
							   (base + (normal * length * 0.45)).
							   (base - (normal * length * 0.45)) }
					   color: self linkColor) ].
	aSymbolOrNil = #circle ifTrue: [
			^ self addChild: (BlElement new
					   geometry: BlEllipseGeometry new;
					   extent: 8 @ 8;
					   position: aPoint - (direction * 4) - (4 @ 4);
					   background: self linkColor;
					   yourself) ].
	aSymbolOrNil = #cross ifTrue: [
			| center border |
			center := aPoint - (direction * 5).
			border := BlBorder paint: self linkColor width: 2.
			self addChild: (self
					 newPolyline: {
							 (center + (direction + normal * 4)).
							 (center - (direction + normal * 4)) }
					 border: border).
			self addChild: (self
					 newPolyline: {
							 (center + (direction - normal * 4)).
							 (center - (direction - normal * 4)) }
					 border: border) ]
]

{ #category : 'links' }
MmdFlowchartElement >> addLink: aLink [
	"Add the line of aLink, a smooth curve along its route, shortened at each end that has a head, then its heads."

	| route points width builder line |
	route := self smooth: (flowchartLayout routeOf: aLink).
	route size < 2 ifTrue: [ ^ self ].
	width := aLink lineStyle = #thick
		         ifTrue: [ 3.5 ]
		         ifFalse: [ 1.5 ].
	points := route copy.
	points at: points size put: (self
			 shorten: route last
			 from: (route at: route size - 1)
			 forHead: aLink targetHead
			 width: width).
	points at: 1 put: (self
			 shorten: route first
			 from: (route at: 2)
			 forHead: aLink sourceHead
			 width: width).
	builder := BlBorder builder
		           paint: self linkColor;
		           width: width;
		           lineJoin: BlStrokeLineJoin round;
		           yourself.
	aLink lineStyle = #dotted ifTrue: [ builder dashArray: #( 3 3 ) ].
	line := self newPolyline: points border: builder build.
	self addChild: line.
	self
		addHead: aLink targetHead
		at: route last
		from: (route at: route size - 1)
		width: width.
	self
		addHead: aLink sourceHead
		at: route first
		from: (route at: 2)
		width: width
]

{ #category : 'nodes' }
MmdFlowchartElement >> addNode: aNode label: aLabel extent: anExtent [
	"Add the element of aNode, in its shape and style, with aLabel in its middle."

	| style fill border element labelOffset |
	style := flowchart styleOf: aNode.
	fill := self colorAt: 'fill' in: style ifAbsent: [ self nodeFill ].
	border := self borderFor: style.
	element := BlElement new
		           extent: anExtent;
		           position: (flowchartLayout centerOf: aNode id) - (anExtent / 2);
		           yourself.
	aNode shape = #cylinder
		ifTrue: [ self drawCylinderIn: element extent: anExtent fill: fill border: border ]
		ifFalse: [
				element
					geometry: (self geometryFor: aNode shape extent: anExtent);
					background: fill;
					border: border ].
	aNode shape = #subroutine ifTrue: [ self drawSubroutineLinesIn: element extent: anExtent border: border ].
	aNode shape = #doubleCircle ifTrue: [
			element addChild: (BlElement new
					 geometry: BlEllipseGeometry new;
					 extent: anExtent - 10;
					 position: 5 @ 5;
					 border: border;
					 yourself) ].
	labelOffset := aNode shape = #asymmetric
		               ifTrue: [ anExtent y / 8 @ 0 ]
		               ifFalse: [ 0 @ 0 ].
	aLabel position: anExtent - aLabel extent / 2 + labelOffset.
	element addChild: aLabel.
	self addChild: element
]

{ #category : 'subgraphs' }
MmdFlowchartElement >> addSubgraph: aSubgraph title: aLabel [
	"Add the box of aSubgraph with aLabel, its title, at the top. Outer subgraphs come first, so inner ones are drawn above them."

	| rectangle box |
	rectangle := (flowchartLayout boundsOfSubgraph: aSubgraph) ifNil: [ ^ self ].
	box := BlElement new
		       position: rectangle origin;
		       extent: rectangle extent;
		       background: self subgraphFill;
		       border: (BlBorder paint: self subgraphStroke width: 1);
		       yourself.
	aLabel position: rectangle width - aLabel width / 2 @ (flowchartLayout titleHeight - aLabel height / 2 + 4).
	box addChild: aLabel.
	self addChild: box
]

{ #category : 'styles' }
MmdFlowchartElement >> borderFor: aStyle [
	"Answer the border of a node: its stroke, its stroke-width and its stroke-dasharray."

	| builder |
	builder := BlBorder builder
		           paint: (self colorAt: 'stroke' in: aStyle ifAbsent: [ self nodeStroke ]);
		           width:
			           ((self numbersIn: (aStyle at: 'stroke-width' ifAbsent: [ '' ]))
				            ifEmpty: [ 1 ]
				            ifNotEmpty: [ :numbers | numbers first ]);
		           yourself.
	(self numbersIn: (aStyle at: 'stroke-dasharray' ifAbsent: [ '' ])) ifNotEmpty: [ :numbers | builder dashArray: numbers asArray ].
	^ builder build
]

{ #category : 'building' }
MmdFlowchartElement >> build [
	"Measure the labels, lay the flowchart out, then add my children: the subgraphs, the links, the nodes and the link labels, in this order so that each is drawn above the ones before."

	| nodeLabels linkLabels nodeExtents labelExtents titles |
	self removeChildren.
	nodeLabels := Dictionary new.
	nodeExtents := Dictionary new.
	flowchart nodes do: [ :node |
			| label |
			label := self newLabel: node label color: (self colorAt: 'color' in: (flowchart styleOf: node) ifAbsent: [ self textColor ]).
			nodeLabels at: node id put: label.
			nodeExtents at: node id put: (self extentOfShape: node shape around: label extent) ].
	linkLabels := IdentityDictionary new.
	labelExtents := IdentityDictionary new.
	flowchart links do: [ :link |
			(link label isNil or: [ link label isEmpty or: [ link isInvisible ] ]) ifFalse: [
					| label |
					label := self newLinkLabel: link label.
					linkLabels at: link put: label.
					labelExtents at: link put: label extent ] ].
	titles := IdentityDictionary new.
	flowchart allSubgraphs do: [ :each | titles at: each put: (self newLabel: each title color: self textColor) ].
	flowchartLayout := MmdFlowchartLayout new
		                   flowchart: flowchart;
		                   nodeExtents: nodeExtents;
		                   labelExtents: labelExtents;
		                   titleExtents: (titles collect: [ :each | each extent ]);
		                   layout;
		                   yourself.
	flowchart allSubgraphs do: [ :each | self addSubgraph: each title: (titles at: each) ].
	flowchart links do: [ :each | each isInvisible ifFalse: [ self addLink: each ] ].
	flowchart nodes do: [ :each | self addNode: each label: (nodeLabels at: each id) extent: (nodeExtents at: each id) ].
	linkLabels keysAndValuesDo: [ :link :label |
			(flowchartLayout labelCenterOf: link) ifNotNil: [ :center |
					label position: center - (label extent / 2).
					self addChild: label ] ].
	self extent: self drawingExtent
]

{ #category : 'styles' }
MmdFlowchartElement >> colorAt: aString in: aStyle ifAbsent: aBlock [
	"Answer the color of the property aString of aStyle, or the value of aBlock if it has none I can read."

	| value |
	value := aStyle at: aString ifAbsent: [ ^ aBlock value ].
	^ (self colorFrom: value) ifNil: [ aBlock value ]
]

{ #category : 'styles' }
MmdFlowchartElement >> colorFrom: aString [
	"Answer the color written aString in CSS, or nil if I cannot read it."

	| text |
	text := aString trimBoth asLowercase.
	text ifEmpty: [ ^ nil ].
	text = 'none' ifTrue: [ ^ Color transparent ].
	^ [
		  text first = $#
			  ifTrue: [ Color fromHexString: text allButFirst ]
			  ifFalse: [
					  (text beginsWith: 'rgb')
						  ifTrue: [
								  | numbers |
								  numbers := ((text copyAfter: $() copyUpTo: $)) substrings: ', /'.
								  numbers := numbers collect: [ :each | each asNumber ].
								  Color
									  r: (numbers at: 1) / 255
									  g: (numbers at: 2) / 255
									  b: (numbers at: 3) / 255
									  alpha: (numbers size > 3
											   ifTrue: [ numbers at: 4 ]
											   ifFalse: [ 1 ]) ]
						  ifFalse: [
						  Color registeredColorNames
							  detect: [ :each | each asLowercase = text ]
							  ifFound: [ :each | Color named: each ]
							  ifNone: [ nil ] ] ] ]
		  on: Error
		  do: [ :error | error return: nil ]
]

{ #category : 'nodes' }
MmdFlowchartElement >> cylinderRadiusFor: aWidth [
	"Answer the vertical radius of the ellipses at the top and the bottom of a cylinder this wide."

	^ aWidth / 12 min: 8
]

{ #category : 'nodes' }
MmdFlowchartElement >> drawCylinderIn: anElement extent: anExtent fill: aColor border: aBorder [
	"Draw a cylinder in anElement: the bottom ellipse, the body that hides its upper half, the sides, then the top ellipse."

	| extent radius |
	extent := anExtent.
	radius := self cylinderRadiusFor: extent x.
	anElement addChild: (BlElement new
			 geometry: BlEllipseGeometry new;
			 extent: extent x @ (2 * radius);
			 position: 0 @ (extent y - (2 * radius));
			 background: aColor;
			 border: aBorder;
			 yourself).
	anElement addChild: (BlElement new
			 extent: extent x @ (extent y - (2 * radius));
			 position: 0 @ radius;
			 background: aColor;
			 yourself).
	{
		0.
		extent x } do: [ :x |
			anElement addChild: (self
					 newPolyline: {
							 (x @ radius).
							 (x @ (extent y - radius)) }
					 border: aBorder) ].
	anElement addChild: (BlElement new
			 geometry: BlEllipseGeometry new;
			 extent: extent x @ (2 * radius);
			 background: aColor;
			 border: aBorder;
			 yourself)
]

{ #category : 'nodes' }
MmdFlowchartElement >> drawSubroutineLinesIn: anElement extent: anExtent border: aBorder [
	"Add the two vertical lines inside the sides of a subroutine."

	| extent |
	extent := anExtent.
	{
		8.
		(extent x - 8) } do: [ :x |
			anElement addChild: (self
					 newPolyline: {
							 (x @ 0).
							 (x @ extent y) }
					 border: aBorder) ]
]

{ #category : 'accessing' }
MmdFlowchartElement >> drawingExtent [
	"Answer the extent of my drawing, which I take as my own."

	^ flowchartLayout bounds corner
]

{ #category : 'nodes' }
MmdFlowchartElement >> extentOfShape: aSymbol around: anExtent [
	"Answer the extent of a node of this shape whose label has anExtent."

	| width height |
	width := anExtent x + 32.
	height := anExtent y + 20.
	aSymbol = #diamond ifTrue: [ ^ (anExtent x + anExtent y + 28) asPoint ].
	aSymbol = #circle ifTrue: [ ^ ((anExtent x squared + anExtent y squared) sqrt + 16) asPoint ].
	aSymbol = #doubleCircle ifTrue: [ ^ ((anExtent x squared + anExtent y squared) sqrt + 28) asPoint ].
	aSymbol = #stadium ifTrue: [ ^ width + (height / 2) @ height ].
	aSymbol = #subroutine ifTrue: [ ^ width + 16 @ height ].
	aSymbol = #cylinder ifTrue: [ ^ width @ (height + (2 * (self cylinderRadiusFor: width))) ].
	aSymbol = #hexagon ifTrue: [ ^ width + (height / 2) @ height ].
	(#( #parallelogram #parallelogramAlt #trapezoid #trapezoidAlt ) includes: aSymbol) ifTrue: [ ^ width + (height * 2 / 3) @ height ].
	aSymbol = #asymmetric ifTrue: [ ^ width + (height / 4) @ height ].
	^ width @ height
]

{ #category : 'accessing' }
MmdFlowchartElement >> flowchart [

	^ flowchart
]

{ #category : 'accessing' }
MmdFlowchartElement >> flowchart: aFlowchart [

	flowchart := aFlowchart.
	self build
]

{ #category : 'accessing' }
MmdFlowchartElement >> flowchartLayout [
	"Answer the MmdFlowchartLayout that placed my children."

	^ flowchartLayout
]

{ #category : 'nodes' }
MmdFlowchartElement >> geometryFor: aSymbol extent: anExtent [

	(self polygonFor: aSymbol extent: anExtent) ifNotNil: [ :vertices | ^ BlPolygonGeometry vertices: vertices ].
	aSymbol = #roundedRectangle ifTrue: [ ^ BlRoundedRectangleGeometry cornerRadius: 6 ].
	aSymbol = #stadium ifTrue: [ ^ BlStadiumGeometry new ].
	(#( #circle #doubleCircle ) includes: aSymbol) ifTrue: [ ^ BlEllipseGeometry new ].
	^ BlRectangleGeometry new
]

{ #category : 'styles' }
MmdFlowchartElement >> numbersIn: aString [
	"Answer the numbers written in aString, such as 2 in 2px or 5 and 5 in 5 5."

	^ ((aString substrings: ' ,') collect: [ :each | each select: [ :character | character isDigit or: [ character = $. ] ] ])
		  reject: [ :each | each isEmpty ]
		  thenCollect: [ :each | each asNumber ]
]

{ #category : 'nodes' }
MmdFlowchartElement >> polygonFor: aSymbol extent: anExtent [
	"Answer the vertices of a node of this shape, or nil if it is not a polygon."

	| w h slant |
	w := anExtent x.
	h := anExtent y.
	slant := h / 3.
	aSymbol = #diamond ifTrue: [
			^ {
				  (w / 2 @ 0).
				  (w @ (h / 2)).
				  (w / 2 @ h).
				  (0 @ (h / 2)) } ].
	aSymbol = #hexagon ifTrue: [
			^ {
				  (h / 4 @ 0).
				  (w - (h / 4) @ 0).
				  (w @ (h / 2)).
				  (w - (h / 4) @ h).
				  (h / 4 @ h).
				  (0 @ (h / 2)) } ].
	aSymbol = #parallelogram ifTrue: [
			^ {
				  (slant @ 0).
				  (w @ 0).
				  (w - slant @ h).
				  (0 @ h) } ].
	aSymbol = #parallelogramAlt ifTrue: [
			^ {
				  (0 @ 0).
				  (w - slant @ 0).
				  (w @ h).
				  (slant @ h) } ].
	aSymbol = #trapezoid ifTrue: [
			^ {
				  (slant @ 0).
				  (w - slant @ 0).
				  (w @ h).
				  (0 @ h) } ].
	aSymbol = #trapezoidAlt ifTrue: [
			^ {
				  (0 @ 0).
				  (w @ 0).
				  (w - slant @ h).
				  (slant @ h) } ].
	aSymbol = #asymmetric ifTrue: [
			^ {
				  (0 @ 0).
				  (w @ 0).
				  (w @ h).
				  (0 @ h).
				  (h / 4 @ (h / 2)) } ].
	^ nil
]

{ #category : 'links' }
MmdFlowchartElement >> shorten: aPoint from: anotherPoint forHead: aSymbolOrNil width: aWidth [
	"Answer where the line must stop before aPoint, coming from anotherPoint, so that the head drawn there is not covered by the line."

	| direction length |
	aSymbolOrNil = #arrow
		ifTrue: [ length := (self headLengthFor: aWidth) - 1 ]
		ifFalse: [
				aSymbolOrNil = #circle ifFalse: [ ^ aPoint ].
				length := 8 ].
	direction := aPoint - anotherPoint.
	direction r = 0 ifTrue: [ ^ aPoint ].
	^ aPoint - (direction normalized * length)
]

{ #category : 'theme' }
MmdFlowchartElement >> subgraphFill [

	^ Color fromHexString: 'FFFFDE'
]

{ #category : 'theme' }
MmdFlowchartElement >> subgraphStroke [

	^ Color fromHexString: 'AAAA33'
]
