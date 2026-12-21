"
I am the abstract Bloc element that draws an MmdDiagram, in the default Mermaid theme. I hold what my subclasses (MmdFlowchartElement, MmdClassDiagramElement) share: the colors and font size of the theme, labels made of one centered text element per line (`newLabel:color:`, `newLinkLabel:`), and the elements that draw lines and polygons given in my coordinates (`newPolyline:border:`, `newPolygon:color:`, `smooth:`).

A subclass builds its children from its diagram and answers `drawingExtent`, the extent of its drawing, which it takes as its own. I am as large as my drawing and do not zoom: `MmdDiagram>>#openInSpace` shows me in a BlZoomAndPanElement.
"
Class {
	#name : 'MmdDiagramElement',
	#superclass : 'BlElement',
	#category : 'Mermaid-Bloc',
	#package : 'Mermaid-Bloc'
}

{ #category : 'instance creation' }
MmdDiagramElement class >> diagramClass [
	"Answer the MmdDiagram subclass I draw."

	^ self subclassResponsibility
]

{ #category : 'instance creation' }
MmdDiagramElement class >> openOn: aString [
	"Parse aString as a Mermaid diagram of my kind and open it in a window where it can be zoomed and panned."

	^ (self diagramClass parse: aString) openInSpace
]

{ #category : 'building' }
MmdDiagramElement >> build [
	"Measure, lay out and add my children from my diagram."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
MmdDiagramElement >> drawingExtent [
	"Answer the extent of my drawing, which I take as my own."

	^ self subclassResponsibility
]

{ #category : 'theme' }
MmdDiagramElement >> fontSize [

	^ 14
]

{ #category : 'links' }
MmdDiagramElement >> headLengthFor: aWidth [

	^ 6 + (aWidth * 2.5)
]

{ #category : 'labels' }
MmdDiagramElement >> linesOf: aString [
	"Answer the lines of a Mermaid text: <br> breaks it, other HTML tags are dropped, and a few entities are replaced."

	| text |
	text := '<br\s*/?>' asRegexIgnoringCase copy: aString replacingMatchesWith: String lf.
	text := text copyReplaceAll: '\n' with: String lf.
	text := '<[^>]*>' asRegex copy: text replacingMatchesWith: ''.
	#( #( '#quot;' '"' ) #( '&quot;' '"' ) #( '&lt;' '<' ) #( '&gt;' '>' ) #( '#lt;' '<' ) #( '#gt;' '>' ) #( '&amp;' '&' )
	   #( '#amp;' '&' ) ) do: [ :each | text := text copyReplaceAll: each first with: each second ].
	^ text lines collect: [ :each | each trimBoth ]
]

{ #category : 'theme' }
MmdDiagramElement >> linkColor [

	^ Color fromHexString: '333333'
]

{ #category : 'theme' }
MmdDiagramElement >> linkLabelBackground [

	^ (Color fromHexString: 'E8E8E8') alpha: 0.85
]

{ #category : 'labels' }
MmdDiagramElement >> newLabel: aString color: aColor [
	"Answer an element with the lines of aString centered one below the other, already measured."

	| label lines |
	label := BlElement new
		         layout: BlLinearLayout vertical;
		         constraintsDo: [ :layoutConstraints |
				         layoutConstraints horizontal fitContent.
				         layoutConstraints vertical fitContent ];
		         yourself.
	lines := self linesOf: aString.
	lines ifEmpty: [ lines := #( '' ) ].
	lines do: [ :each |
			label addChild: (BlTextElement new
					 labelMeasurement;
					 text: (each asRopedText
							  fontSize: self fontSize;
							  foreground: aColor;
							  yourself);
					 constraintsDo: [ :layoutConstraints | layoutConstraints linear horizontal alignCenter ];
					 yourself) ].
	label forceLayout.
	^ label
]

{ #category : 'labels' }
MmdDiagramElement >> newLinkLabel: aString [
	"Answer the label of a link: its text on a light background, already measured."

	| label |
	label := self newLabel: aString color: self textColor.
	label
		padding: (BlInsets
				 top: 1
				 left: 4
				 bottom: 1
				 right: 4);
		background: self linkLabelBackground;
		forceLayout.
	^ label
]

{ #category : 'drawing' }
MmdDiagramElement >> newPolygon: aCollection color: aColor [
	"Answer an element filling the polygon through the points of aCollection, given in the coordinates of its parent."

	| origin corner |
	origin := aCollection inject: aCollection first into: [ :min :each | min min: each ].
	corner := aCollection inject: aCollection first into: [ :max :each | max max: each ].
	^ BlElement new
		  geometry: (BlPolygonGeometry vertices: (aCollection collect: [ :each | each - origin ] as: Array));
		  position: origin;
		  extent: corner - origin;
		  background: aColor;
		  yourself
]

{ #category : 'drawing' }
MmdDiagramElement >> newPolyline: aCollection border: aBorder [
	"Answer an element drawing an open line through the points of aCollection, given in the coordinates of its parent."

	| margin origin corner |
	margin := aBorder width + 2.
	origin := (aCollection inject: aCollection first into: [ :min :each | min min: each ]) - margin.
	corner := (aCollection inject: aCollection first into: [ :max :each | max max: each ]) + margin.
	^ BlElement new
		  geometry: (BlPolylineGeometry vertices: (aCollection collect: [ :each | each - origin ] as: Array));
		  position: origin;
		  extent: corner - origin;
		  border: aBorder;
		  outskirts: BlOutskirts centered;
		  yourself
]

{ #category : 'theme' }
MmdDiagramElement >> nodeFill [

	^ Color fromHexString: 'ECECFF'
]

{ #category : 'theme' }
MmdDiagramElement >> nodeStroke [

	^ Color fromHexString: '9370DB'
]

{ #category : 'links' }
MmdDiagramElement >> smooth: aCollection [
	"Answer points along a Catmull-Rom spline through the points of aCollection: a smooth curve that goes through each of them, the label of a link included."

	| controls points |
	aCollection size <= 2 ifTrue: [ ^ aCollection asArray ].
	controls := { aCollection first } , aCollection asArray , { aCollection last }.
	points := OrderedCollection with: aCollection first.
	1 to: controls size - 3 do: [ :index |
			| p0 p1 p2 p3 |
			p0 := controls at: index.
			p1 := controls at: index + 1.
			p2 := controls at: index + 2.
			p3 := controls at: index + 3.
			1 to: 10 do: [ :step |
					| t |
					t := step / 10.0.
					points add:
						p1 * 2 + (p2 - p0 * t) + (p0 * 2 - (p1 * 5) + (p2 * 4) - p3 * (t raisedTo: 2))
						+ (p1 * 3 - p0 - (p2 * 3) + p3 * (t raisedTo: 3)) / 2 ] ].
	^ points asArray
]

{ #category : 'theme' }
MmdDiagramElement >> textColor [

	^ Color fromHexString: '333333'
]
