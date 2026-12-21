"
I draw an MmdClassDiagram with Bloc, in the default Mermaid theme: each class (MmdClass) as a box with three compartments (its annotations and name, its attributes, its methods; abstract members in italic, static ones underlined), and each relation (MmdRelation) as a line, dashed or solid, with its heads (hollow triangle for inheritance, filled or hollow diamond for composition or aggregation, open arrow for association), its label and its cardinalities.

Collaborators: I place the boxes with MmdFlowchartLayout. For that I make a placement MmdFlowchart, with one node per class (its id is the class name) and one MmdFlowLink per relation, from the left class to the right one; `placementLinks` maps each relation to its link, and `placementLayout` is the layout computed once I have measured the boxes and labels.

Main API: `MmdClassDiagramElement classDiagram: aClassDiagram`, or `aClassDiagram asElement`; `MmdClassDiagram>>#openInSpace` shows me zoomable.

```
(MmdClassDiagram parse: 'classDiagram
    Animal <|-- Duck
    Animal : +int age
    Animal : +isMammal() bool') openInSpace
```
"
Class {
	#name : 'MmdClassDiagramElement',
	#superclass : 'MmdDiagramElement',
	#instVars : [
		'classDiagram',
		'placementLinks',
		'placementLayout'
	],
	#category : 'Mermaid-Bloc',
	#package : 'Mermaid-Bloc'
}

{ #category : 'instance creation' }
MmdClassDiagramElement class >> classDiagram: aClassDiagram [

	^ self new classDiagram: aClassDiagram
]

{ #category : 'instance creation' }
MmdClassDiagramElement class >> diagramClass [

	^ MmdClassDiagram
]

{ #category : 'building' }
MmdClassDiagramElement >> addCardinality: aStringOrNil at: aPoint from: anotherPoint [
	"Add the cardinality of a relation end, beside the line near aPoint, coming from anotherPoint."

	| direction normal label |
	aStringOrNil ifNil: [ ^ self ].
	direction := (aPoint - anotherPoint) normalized.
	normal := direction y negated @ direction x.
	label := self newLabel: aStringOrNil color: self textColor.
	label position: aPoint - (direction * 22) + (normal * 12) - (label extent / 2).
	self addChild: label
]

{ #category : 'building' }
MmdClassDiagramElement >> addHead: aSymbolOrNil at: aPoint from: anotherPoint [
	"Add the head of a relation that ends at aPoint, coming from anotherPoint: a hollow triangle (#inheritance), a filled or hollow diamond (#composition, #aggregation) or an open arrow (#association)."

	| direction normal border |
	aSymbolOrNil ifNil: [ ^ self ].
	direction := (aPoint - anotherPoint) normalized.
	normal := direction y negated @ direction x.
	border := BlBorder paint: self linkColor width: 1.
	aSymbolOrNil = #association ifTrue: [
		^ self addChild: (self
			   newPolyline: {
				   (aPoint - (direction * 10) + (normal * 5)).
				   aPoint.
				   (aPoint - (direction * 10) - (normal * 5)) }
			   border: border) ].
	^ self addChild: ((self
		    newPolygon: (aSymbolOrNil = #inheritance
			     ifTrue: [
				     {
					     aPoint.
					     (aPoint - (direction * 14) + (normal * 7)).
					     (aPoint - (direction * 14) - (normal * 7)) } ]
			     ifFalse: [
				     {
					     aPoint.
					     (aPoint - (direction * 8) + (normal * 5)).
					     (aPoint - (direction * 16)).
					     (aPoint - (direction * 8) - (normal * 5)) } ])
		    color: (aSymbolOrNil = #composition
			     ifTrue: [ self linkColor ]
			     ifFalse: [ Color white ]))
			   border: border;
			   yourself)
]

{ #category : 'building' }
MmdClassDiagramElement >> addRelation: aRelation [
	"Add the line of aRelation along the route of its placement link, shortened at each end that has a head, then its heads and its cardinalities."

	| route points builder |
	route := self smooth: (placementLayout routeOf: (placementLinks at: aRelation)).
	route size < 2 ifTrue: [ ^ self ].
	points := route copy.
	points at: 1 put: (self shorten: route first from: (route at: 2) forHead: aRelation leftHead).
	points at: points size put: (self shorten: route last from: (route at: route size - 1) forHead: aRelation rightHead).
	builder := BlBorder builder
		           paint: self linkColor;
		           width: 1;
		           lineJoin: BlStrokeLineJoin round;
		           yourself.
	aRelation isDashed ifTrue: [ builder dashArray: #( 3 3 ) ].
	self addChild: (self newPolyline: points border: builder build).
	self addHead: aRelation leftHead at: route first from: (route at: 2).
	self addHead: aRelation rightHead at: route last from: (route at: route size - 1).
	self addCardinality: aRelation leftCardinality at: route first from: (route at: 2).
	self addCardinality: aRelation rightCardinality at: route last from: (route at: route size - 1)
]

{ #category : 'accessing' }
MmdClassDiagramElement >> boxPadding [

	^ 8
]

{ #category : 'building' }
MmdClassDiagramElement >> build [
	"Measure the boxes and the labels, place them with a flowchart layout, then add my children: the relations, the boxes and the labels, in this order so that each is drawn above the ones before."

	| boxes placement labels |
	self removeChildren.
	boxes := OrderedDictionary new.
	classDiagram classes do: [ :each | boxes at: each name put: (self newBoxFor: each) ].
	placement := MmdFlowchart new.
	placement direction: classDiagram direction.
	boxes keysDo: [ :each | placement ensureNodeWithId: each ].
	placementLinks := IdentityDictionary new.
	classDiagram relations do: [ :each |
		placementLinks at: each put: (placement addLink: (MmdFlowLink new
			  source: each left;
			  target: each right;
			  yourself)) ].
	labels := IdentityDictionary new.
	classDiagram relations do: [ :each |
		each label ifNotNil: [ :text | labels at: (placementLinks at: each) put: (self newLinkLabel: text) ] ].
	placementLayout := MmdFlowchartLayout new
		                   flowchart: placement;
		                   nodeExtents: (boxes collect: [ :each | each extent ]);
		                   labelExtents: (labels collect: [ :each | each extent ]);
		                   titleExtents: IdentityDictionary new;
		                   layout;
		                   yourself.
	classDiagram relations do: [ :each | self addRelation: each ].
	boxes keysAndValuesDo: [ :name :box |
		box position: (placementLayout centerOf: name) - (box extent / 2).
		self addChild: box ].
	labels keysAndValuesDo: [ :link :label |
		(placementLayout labelCenterOf: link) ifNotNil: [ :center |
			label position: center - (label extent / 2).
			self addChild: label ] ].
	self extent: self drawingExtent
]

{ #category : 'accessing' }
MmdClassDiagramElement >> classDiagram [

	^ classDiagram
]

{ #category : 'accessing' }
MmdClassDiagramElement >> classDiagram: aClassDiagram [

	classDiagram := aClassDiagram.
	self build
]

{ #category : 'accessing' }
MmdClassDiagramElement >> drawingExtent [

	^ placementLayout bounds corner
]

{ #category : 'building' }
MmdClassDiagramElement >> newBoxFor: aClass [
	"Answer the box of aClass, already measured: its annotations and name, its attributes and its methods, in three compartments."

	| header compartments width y box |
	header := self
		          newLabel: (String lf join: (aClass annotations collect: [ :each | '«' , each , '»' ]) , { aClass displayName })
		          color: self textColor.
	compartments := {
		                header.
		                (self newMembersLabel: aClass attributes).
		                (self newMembersLabel: aClass methods) }.
	width := (compartments inject: 0 into: [ :max :each | max max: each width ]) + (2 * self boxPadding).
	box := BlElement new
		       background: self nodeFill;
		       border: (BlBorder paint: self nodeStroke width: 1);
		       yourself.
	y := 0.
	compartments withIndexDo: [ :each :index |
		index > 1 ifTrue: [
			box addChild: (self
				 newPolyline: {
					 (0 @ y).
					 (width @ y) }
				 border: (BlBorder paint: self nodeStroke width: 1)) ].
		each position: (index = 1
			 ifTrue: [ width - each width / 2 ]
			 ifFalse: [ self boxPadding ]) @ (y + (self boxPadding / 2)).
		box addChild: each.
		y := y + each height + self boxPadding ].
	box
		extent: width @ y;
		forceLayout.
	^ box
]

{ #category : 'building' }
MmdClassDiagramElement >> newMembersLabel: members [
	"Answer an element with one line per member of members, aligned on the left, already measured: abstract members in italic, static ones underlined."

	| label |
	label := BlElement new
		         layout: BlLinearLayout vertical;
		         constraintsDo: [ :layoutConstraints |
			         layoutConstraints horizontal fitContent.
			         layoutConstraints vertical fitContent ];
		         yourself.
	members do: [ :each |
		| text |
		text := each displayString asRopedText
			        fontSize: self fontSize;
			        foreground: self textColor;
			        yourself.
		each isAbstract ifTrue: [ text italic ].
		each isStatic ifTrue: [ text underline ].
		label addChild: (BlTextElement new
			 labelMeasurement;
			 text: text;
			 constraintsDo: [ :layoutConstraints | layoutConstraints linear horizontal alignLeft ];
			 yourself) ].
	label forceLayout.
	^ label
]

{ #category : 'building' }
MmdClassDiagramElement >> shorten: aPoint from: anotherPoint forHead: aSymbolOrNil [
	"Answer where the line must stop before aPoint, coming from anotherPoint, so that it does not cross the head drawn there."

	| length |
	length := Dictionary new
		          at: #inheritance put: 14;
		          at: #composition put: 16;
		          at: #aggregation put: 16;
		          at: aSymbolOrNil ifAbsent: [ ^ aPoint ].
	^ aPoint - ((aPoint - anotherPoint) normalized * length)
]
