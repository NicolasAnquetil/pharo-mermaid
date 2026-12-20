"
I compute where the nodes, links and link labels of an MmdFlowchart go, as plain geometry: I know nothing of Bloc. MmdFlowchartElement gives me the extent of each node, of each link label and of each subgraph title, which it measures first, and reads back my results.

```
layout := MmdFlowchartLayout new
	flowchart: aFlowchart;
	nodeExtents: (Dictionary with: 'A' -> (80 @ 40) ...);
	labelExtents: (IdentityDictionary with: aLink -> (30 @ 18) ...);
	titleExtents: (IdentityDictionary with: aSubgraph -> (60 @ 18) ...);
	layout;
	yourself.
layout centerOf: 'A'.
layout routeOf: aLink.	""the points of the link, from the border of its source to the border of its target""
layout labelCenterOf: aLink.
layout boundsOfSubgraph: aSubgraph.
layout bounds.	""starts at 0@0""
```

I am a layered layout in the manner of Sugiyama, as dagre draws Mermaid flowcharts:
1. I rank each node by the longest path from the sources, ignoring the links that close a cycle (found by a depth first search in the order of the nodes). A link of length n spans 2n ranks: the rank in between holds its label. A link to or from a subgraph puts all the nodes of the subgraph after or before its other end.
2. I choose the node that stands for each end of each link (`linkEnds`): for a subgraph, its node nearest to the other end. The links that go up are `reversedLinks`.
3. I replace each link spanning several ranks by a chain of dummy vertices, one per rank (`chains`), so that links bend around the nodes. A dummy vertex is an Array of the link and its rank.
4. I order the vertices of each rank by barycenter, sweeping down and up, keep the order with the fewest crossings, and keep the vertices of each subgraph together (`clusterPaths`).
5. I place each rank across the flow, nearer and nearer to the average of the neighbours of each vertex while keeping the gaps, then the ranks along the flow, with room for the titles of the subgraphs.
6. I turn the positions according to the direction of the flowchart, and cut each route where it leaves its nodes, or the box of a subgraph.

`cross` and `main` are the positions across and along the flow, before I turn them. Subgraph boxes are rectangles around their nodes: two subgraphs whose nodes share ranks can still overlap.
"
Class {
	#name : 'MmdFlowchartLayout',
	#superclass : 'Object',
	#instVars : [
		'flowchart',
		'nodeExtents',
		'labelExtents',
		'rankGap',
		'nodeGap',
		'clusterPadding',
		'titleHeight',
		'reversedLinks',
		'ranks',
		'layers',
		'upper',
		'lower',
		'order',
		'chains',
		'clusterPaths',
		'cross',
		'main',
		'centers',
		'routes',
		'labelCenters',
		'bounds',
		'titleExtents',
		'activeLinks',
		'linkEnds'
	],
	#category : 'Mermaid-Bloc',
	#package : 'Mermaid-Bloc'
}

{ #category : 'layout' }
MmdFlowchartLayout >> assignCrossPositions [
	"Place the vertices of each layer across the flow, side by side, then move them several times towards the average position of their neighbours."

	cross := Dictionary new.
	layers do: [ :layer |
			| position |
			position := 0.
			layer withIndexDo: [ :vertex :index |
					index > 1 ifTrue: [ position := position + (self separationBetween: (layer at: index - 1) and: vertex) ].
					cross at: vertex put: position ] ].
	8 timesRepeat: [
			2 to: layers size do: [ :index | self placeLayer: (layers at: index) towards: { upper } ].
			layers size - 1 to: 1 by: -1 do: [ :index | self placeLayer: (layers at: index) towards: { lower } ] ].
	1 to: layers size do: [ :index |
			self placeLayer: (layers at: index) towards: {
					upper.
					lower } ]
]

{ #category : 'layout' }
MmdFlowchartLayout >> assignMainPositions [
	"Place the layers along the flow, each as thick as its thickest vertex, with room for the titles and the padding of the subgraphs that start or end in it."

	| firstLayers lastLayers position |
	firstLayers := IdentityDictionary new.
	lastLayers := IdentityDictionary new.
	layers withIndexDo: [ :layer :index |
			layer do: [ :vertex |
					(self isDummy: vertex) ifFalse: [
							(self pathOf: vertex) do: [ :subgraph |
									firstLayers at: subgraph put: ((firstLayers at: subgraph ifAbsent: [ index ]) min: index).
									lastLayers at: subgraph put: ((lastLayers at: subgraph ifAbsent: [ index ]) max: index) ] ] ] ].
	main := Dictionary new.
	position := 0.
	layers withIndexDo: [ :layer :index |
			| thickness |
			thickness := layer inject: 0 into: [ :max :each | max max: (self mainSizeOf: (self extentOf: each)) ].
			position := position + ((firstLayers count: [ :each | each = index ]) * (clusterPadding + titleHeight)).
			layer do: [ :each | main at: each put: position + (thickness / 2) ].
			position := position + thickness + (rankGap / 2) + ((lastLayers count: [ :each | each = index ]) * clusterPadding) ]
]

{ #category : 'layout' }
MmdFlowchartLayout >> assignRanks [
	"Rank each node: the longest path from the sources, a link of length n spanning 2n ranks, ignoring the links that close cycles. A link to or from a subgraph puts all its nodes after or before the other end. A source is then moved down next to the nodes it links to."

	| ids edges outgoing visited onStack visit reversed dagEdges incoming queue minimum |
	ids := flowchart nodes collect: [ :each | each id ].
	edges := OrderedCollection new.
	self layoutLinks do: [ :link |
			(self idsOf: link source) do: [ :from |
					(self idsOf: link target) do: [ :to |
							from = to ifFalse: [
									edges add: {
											from.
											to.
											(2 * link length) } ] ] ] ].
	outgoing := Dictionary new.
	edges do: [ :each | (outgoing at: each first ifAbsentPut: [ OrderedCollection new ]) add: each ].
	reversed := IdentitySet new.
	visited := Set new.
	onStack := Set new.
	visit := nil.
	visit := [ :id |
		         visited add: id.
		         onStack add: id.
		         (outgoing at: id ifAbsent: [ #(  ) ]) do: [ :edge |
				         (onStack includes: edge second)
					         ifTrue: [ reversed add: edge ]
					         ifFalse: [ (visited includes: edge second) ifFalse: [ visit value: edge second ] ] ].
		         onStack remove: id ].
	ids do: [ :each | (visited includes: each) ifFalse: [ visit value: each ] ].
	dagEdges := Dictionary new.
	incoming := Dictionary new.
	ids do: [ :each | incoming at: each put: 0 ].
	edges do: [ :each |
			| edge |
			edge := (reversed includes: each)
				        ifTrue: [
						        {
							        each second.
							        each first.
							        each third } ]
				        ifFalse: [ each ].
			(dagEdges at: edge first ifAbsentPut: [ OrderedCollection new ]) add: edge.
			incoming at: edge second put: (incoming at: edge second) + 1 ].
	ranks := Dictionary new.
	ids do: [ :each | ranks at: each put: 0 ].
	queue := OrderedCollection withAll: (ids select: [ :each | (incoming at: each) = 0 ]).
	incoming := incoming copy.
	[ queue isEmpty ] whileFalse: [
			| id |
			id := queue removeFirst.
			(dagEdges at: id ifAbsent: [ #(  ) ]) do: [ :edge |
					ranks at: edge second put: ((ranks at: edge second) max: (ranks at: id) + edge third).
					incoming at: edge second put: (incoming at: edge second) - 1.
					(incoming at: edge second) = 0 ifTrue: [ queue add: edge second ] ] ].
	ids do: [ :id |
			((dagEdges anySatisfy: [ :all | all anySatisfy: [ :edge | edge second = id ] ]) not and: [
				 (dagEdges at: id ifAbsent: [ #(  ) ]) isNotEmpty ]) ifTrue: [
					ranks
						at: id
						put: ((dagEdges at: id) inject: SmallInteger maxVal into: [ :rank :edge | rank min: (ranks at: edge second) - edge third ]) ] ].
	minimum := ranks isEmpty
		           ifTrue: [ 0 ]
		           ifFalse: [ ranks values min ].
	ranks keysAndValuesDo: [ :id :rank | ranks at: id put: rank - minimum ].
	self resolveLinkEnds
]

{ #category : 'private' }
MmdFlowchartLayout >> borderOf: aRectangle from: anInsidePoint to: anOutsidePoint [
	"Answer where the segment from anInsidePoint to anOutsidePoint crosses the border of aRectangle, by bisection."

	| inside outside |
	inside := anInsidePoint.
	outside := anOutsidePoint.
	30 timesRepeat: [
			| middle |
			middle := inside + outside / 2.
			(aRectangle containsPoint: middle)
				ifTrue: [ inside := middle ]
				ifFalse: [ outside := middle ] ].
	^ outside
]

{ #category : 'results' }
MmdFlowchartLayout >> bounds [
	"Answer the rectangle around everything I placed, nodes, links and labels."

	^ bounds
]

{ #category : 'results' }
MmdFlowchartLayout >> boundsOfNode: aNodeId [

	^ Rectangle center: (self centerOf: aNodeId) extent: (nodeExtents at: aNodeId)
]

{ #category : 'results' }
MmdFlowchartLayout >> boundsOfSubgraph: aSubgraph [
	"Answer the box of aSubgraph: around its nodes and those of its subgraphs, with a padding and room for its title above, and at least as wide as its title. Answer nil if it has no node."

	| rectangles box missing |
	rectangles := aSubgraph allNodeIds collect: [ :each | Rectangle center: (centers at: each) extent: (nodeExtents at: each) ].
	rectangles ifEmpty: [ ^ nil ].
	box := rectangles allButFirst inject: rectangles first into: [ :all :each | all merge: each ].
	aSubgraph subgraphs do: [ :each | (self boundsOfSubgraph: each) ifNotNil: [ :inner | box := box merge: inner ] ].
	box := box origin - (clusterPadding @ (clusterPadding + titleHeight)) corner: box corner + clusterPadding.
	missing := (titleExtents ifNil: [ 0 ] ifNotNil: [ (titleExtents at: aSubgraph ifAbsent: [ 0 @ 0 ]) x + (2 * clusterPadding) ]) - box width.
	missing > 0 ifTrue: [ box := box expandBy: (missing / 2 @ 0 corner: missing / 2 @ 0) ].
	^ box
]

{ #category : 'layout' }
MmdFlowchartLayout >> buildLayers [
	"Put each node in the layer of its rank, and replace each link by a chain of dummy vertices, one in each layer it crosses."

	layers := (1 to: (ranks isEmpty
			            ifTrue: [ 1 ]
			            ifFalse: [ ranks values max + 1 ])) collect: [ :each | OrderedCollection new ].
	flowchart nodes do: [ :each | (layers at: (ranks at: each id) + 1) add: each id ].
	upper := Dictionary new.
	lower := Dictionary new.
	chains := IdentityDictionary new.
	self layoutLinks do: [ :link |
			| top bottom chain |
			top := self upperOf: link.
			bottom := self lowerOf: link.
			chain := OrderedCollection with: top.
			(ranks at: top) + 1 to: (ranks at: bottom) - 1 do: [ :rank |
					| dummy |
					dummy := Array with: link with: rank.
					ranks at: dummy put: rank.
					(layers at: rank + 1) add: dummy.
					chain add: dummy ].
			chain add: bottom.
			chain overlappingPairsDo: [ :above :below |
					(lower at: above ifAbsentPut: [ OrderedCollection new ]) add: below.
					(upper at: below ifAbsentPut: [ OrderedCollection new ]) add: above ].
			chains at: link put: ((reversedLinks includes: link)
					 ifTrue: [ chain reversed ]
					 ifFalse: [ chain ]) ]
]

{ #category : 'results' }
MmdFlowchartLayout >> centerOf: aNodeId [

	^ centers at: aNodeId
]

{ #category : 'private' }
MmdFlowchartLayout >> clip: aPoint toNode: aNodeId [
	"Answer where the segment from the center of the node to aPoint leaves the shape of the node."

	| center delta halfWidth halfHeight shape scale |
	center := centers at: aNodeId.
	delta := aPoint - center.
	(delta x = 0 and: [ delta y = 0 ]) ifTrue: [ ^ center ].
	halfWidth := (nodeExtents at: aNodeId) x / 2.
	halfHeight := (nodeExtents at: aNodeId) y / 2.
	shape := (flowchart nodeWithId: aNodeId) shape.
	scale := (#( #circle #doubleCircle ) includes: shape)
		         ifTrue: [ 1 / ((delta x / halfWidth) squared + (delta y / halfHeight) squared) sqrt ]
		         ifFalse: [
				         shape = #diamond
					         ifTrue: [ 1 / (delta x abs / halfWidth + (delta y abs / halfHeight)) ]
					         ifFalse: [
							         (delta x = 0
								          ifTrue: [ Float infinity ]
								          ifFalse: [ halfWidth / delta x abs ]) min: (delta y = 0
									          ifTrue: [ Float infinity ]
									          ifFalse: [ halfHeight / delta y abs ]) ] ].
	^ center + (delta * (scale min: 1))
]

{ #category : 'private' }
MmdFlowchartLayout >> clipStartOf: anArray to: anId [
	"Answer the points of anArray, which start at the center of the node or of a node of the subgraph anId, starting instead where they leave the node or the box of the subgraph."

	| box index |
	(self isSubgraphEnd: anId) ifFalse: [
			^ anArray copy
				  at: 1 put: (self clip: (anArray at: 2) toNode: anId);
				  yourself ].
	box := self boundsOfSubgraph: (flowchart subgraphWithId: anId ifAbsent: [ ^ anArray ]).
	index := (1 to: anArray size) detect: [ :each | (box containsPoint: (anArray at: each)) not ] ifNone: [ ^ anArray ].
	index = 1 ifTrue: [ ^ anArray ].
	^ { (self borderOf: box from: (anArray at: index - 1) to: (anArray at: index)) } , (anArray allButFirst: index - 1)
]

{ #category : 'accessing' }
MmdFlowchartLayout >> clusterPadding [
	"Answer the space between a subgraph's box and its nodes."

	^ clusterPadding
]

{ #category : 'private' }
MmdFlowchartLayout >> computeBounds [

	| rectangles |
	rectangles := OrderedCollection new.
	flowchart nodes do: [ :each | rectangles add: (Rectangle center: (centers at: each id) extent: (nodeExtents at: each id)) ].
	routes do: [ :points | points do: [ :each | rectangles add: (each extent: 0 @ 0) ] ].
	labelCenters keysAndValuesDo: [ :link :center |
		rectangles add: (Rectangle center: center extent: (labelExtents at: link ifAbsent: [ 0 @ 0 ])) ].
	flowchart allSubgraphs do: [ :each | (self boundsOfSubgraph: each) ifNotNil: [ :rectangle | rectangles add: rectangle ] ].
	rectangles ifEmpty: [ ^ 0 @ 0 extent: 0 @ 0 ].
	^ rectangles allButFirst inject: rectangles first into: [ :all :each | all merge: each ]
]

{ #category : 'layout' }
MmdFlowchartLayout >> computeClusterPaths [
	"Map each node id to the subgraphs it is in, outermost first."

	| visit |
	clusterPaths := Dictionary new.
	visit := nil.
	visit := [ :subgraph :path |
		         | subgraphPath |
		         subgraphPath := path copyWith: subgraph.
		         subgraph nodeIds do: [ :each | clusterPaths at: each put: subgraphPath ].
		         subgraph subgraphs do: [ :each | visit value: each value: subgraphPath ] ].
	flowchart subgraphs do: [ :each | visit value: each value: #(  ) ]
]

{ #category : 'layout' }
MmdFlowchartLayout >> computeResults [
	"Answer the centers of the nodes, the routes of the links and the centers of their labels, moved so that the drawing starts at 0@0."

	| offset |
	centers := Dictionary new.
	flowchart nodes do: [ :each | centers at: each id put: (self pointOf: each id) ].
	routes := IdentityDictionary new.
	labelCenters := IdentityDictionary new.
	self layoutLinks do: [ :link |
			| points |
			points := ((chains at: link) collect: [ :each | self pointOf: each ]) asArray.
			points := self clipStartOf: points to: link source.
			points := (self clipStartOf: points reversed to: link target) reversed.
			routes at: link put: points.
			labelCenters at: link put: (self pointOf: (self labelVertexOf: link)) ].
	flowchart links do: [ :link |
		(link source = link target and: [ (self isSubgraphEnd: link source) not ]) ifTrue: [ self routeLoop: link ] ].
	bounds := self computeBounds.
	offset := bounds origin negated.
	centers keysAndValuesDo: [ :id :center | centers at: id put: center + offset ].
	routes keysAndValuesDo: [ :link :points | routes at: link put: (points collect: [ :each | each + offset ]) ].
	labelCenters keysAndValuesDo: [ :link :center | labelCenters at: link put: center + offset ].
	bounds := bounds translateBy: offset
]

{ #category : 'private' }
MmdFlowchartLayout >> crossSizeOf: anExtent [

	^ self isHorizontal
		  ifTrue: [ anExtent y ]
		  ifFalse: [ anExtent x ]
]

{ #category : 'private' }
MmdFlowchartLayout >> crossings [
	"Answer how many pairs of links cross between consecutive layers."

	| count |
	count := 0.
	layers do: [ :layer |
			| segments |
			segments := OrderedCollection new.
			layer do: [ :vertex |
				(lower at: vertex ifAbsent: [ #(  ) ]) do: [ :below | segments add: (order at: vertex) @ (order at: below) ] ].
			1 to: segments size do: [ :i |
					i + 1 to: segments size do: [ :j |
							| a b |
							a := segments at: i.
							b := segments at: j.
							a x - b x * (a y - b y) < 0 ifTrue: [ count := count + 1 ] ] ] ].
	^ count
]

{ #category : 'private' }
MmdFlowchartLayout >> extentOf: aVertex [
	"Answer the extent aVertex takes: that of its node, that of the label of its link if it holds it, or nothing for another dummy vertex."

	(self isDummy: aVertex) ifFalse: [ ^ nodeExtents at: aVertex ifAbsent: [ 0 @ 0 ] ].
	(self isLabelVertex: aVertex) ifTrue: [ ^ labelExtents at: aVertex first ifAbsent: [ 0 @ 0 ] ].
	^ 0 @ 0
]

{ #category : 'accessing' }
MmdFlowchartLayout >> flowchart [

	^ flowchart
]

{ #category : 'accessing' }
MmdFlowchartLayout >> flowchart: aFlowchart [

	flowchart := aFlowchart
]

{ #category : 'private' }
MmdFlowchartLayout >> groupClusters: aLayer [
	"Answer the vertices of aLayer reordered so that those of a same subgraph are next to each other, at the average position of the subgraph, and so on in nested subgraphs.
	Each vertex gets a key per level of nesting: for a subgraph, the average position of its vertices with, to break ties, the position of its first vertex; for a vertex in no subgraph at that level, its own position twice. The vertices of a subgraph share their key at its level, so nothing comes between them."

	| positions averages firsts depth keys |
	positions := Dictionary new.
	aLayer withIndexDo: [ :vertex :index | positions at: vertex put: index ].
	averages := IdentityDictionary new.
	firsts := IdentityDictionary new.
	depth := 0.
	aLayer do: [ :vertex |
			| path |
			path := self pathOf: vertex.
			depth := depth max: path size.
			path do: [ :subgraph |
					(averages at: subgraph ifAbsentPut: [ OrderedCollection new ]) add: (positions at: vertex).
					firsts at: subgraph ifAbsentPut: [ positions at: vertex ] ] ].
	depth = 0 ifTrue: [ ^ aLayer ].
	averages keysAndValuesDo: [ :subgraph :all | averages at: subgraph put: all average ].
	keys := Dictionary new.
	aLayer do: [ :vertex |
			| path position |
			path := self pathOf: vertex.
			position := positions at: vertex.
			keys at: vertex put: ((1 to: depth) collect: [ :level |
						 level <= path size
							 ifTrue: [ (averages at: (path at: level)) @ (firsts at: (path at: level)) ]
							 ifFalse: [ position @ position ] ]) , { (position @ position) } ].
	^ (aLayer asSortedCollection: [ :a :b | self key: (keys at: a) isBefore: (keys at: b) ]) asOrderedCollection
]

{ #category : 'private' }
MmdFlowchartLayout >> idsOf: anId [
	"Answer the ids of the nodes that a link end with this id stands for: the node itself, or all the nodes of a subgraph."

	flowchart nodeWithId: anId ifAbsent: [ ^ (flowchart subgraphWithId: anId ifAbsent: [ ^ #(  ) ]) allNodeIds ].
	^ { anId }
]

{ #category : 'initialization' }
MmdFlowchartLayout >> initialize [

	super initialize.
	nodeExtents := Dictionary new.
	labelExtents := Dictionary new.
	rankGap := 50.
	nodeGap := 40.
	clusterPadding := 16.
	titleHeight := 24
]

{ #category : 'private' }
MmdFlowchartLayout >> isDummy: aVertex [

	^ aVertex isString not
]

{ #category : 'private' }
MmdFlowchartLayout >> isHorizontal [

	^ #( #LR #RL ) includes: flowchart direction
]

{ #category : 'private' }
MmdFlowchartLayout >> isLabelVertex: aVertex [

	^ (self isDummy: aVertex) and: [ (self labelVertexOf: aVertex first) = aVertex ]
]

{ #category : 'private' }
MmdFlowchartLayout >> isSubgraphEnd: anId [
	"Answer whether a link end with this id is a subgraph rather than a node."

	flowchart nodeWithId: anId ifAbsent: [ ^ true ].
	^ false
]

{ #category : 'private' }
MmdFlowchartLayout >> key: anArray isBefore: anotherArray [
	"Compare two keys of groupClusters:, level by level, each level by value then by tie breaker."

	anArray with: anotherArray do: [ :a :b | a = b ifFalse: [ ^ a x < b x or: [ a x = b x and: [ a y < b y ] ] ] ].
	^ true
]

{ #category : 'results' }
MmdFlowchartLayout >> labelCenterOf: aLink [
	"Answer the center of the label of aLink, or nil if I did not route it."

	^ labelCenters at: aLink ifAbsent: [ nil ]
]

{ #category : 'accessing' }
MmdFlowchartLayout >> labelExtents: aDictionary [
	"Set the extent of the label of each link that has one, by link."

	labelExtents := aDictionary
]

{ #category : 'private' }
MmdFlowchartLayout >> labelVertexOf: aLink [
	"Answer the dummy vertex in the middle of the chain of aLink, where its label goes."

	| chain |
	chain := chains at: aLink.
	^ chain at: chain size + 1 // 2
]

{ #category : 'layout' }
MmdFlowchartLayout >> layout [
	"Compute my results from the flowchart and the extents."

	activeLinks := nil.
	self computeClusterPaths.
	self assignRanks.
	self buildLayers.
	self orderLayers.
	self assignCrossPositions.
	self assignMainPositions.
	self computeResults
]

{ #category : 'private' }
MmdFlowchartLayout >> layoutLinks [
	"Answer the links that take part in the layered layout: all but the loops from a node to itself, the links to an empty subgraph and, once ranked, the links between a subgraph and one of its own nodes."

	^ activeLinks ifNil: [
			  activeLinks := flowchart links select: [ :each |
				                 each source ~= each target and: [
					                 (self idsOf: each source) isNotEmpty and: [ (self idsOf: each target) isNotEmpty ] ] ] ]
]

{ #category : 'private' }
MmdFlowchartLayout >> lowerOf: aLink [

	^ (reversedLinks includes: aLink)
		  ifTrue: [ self sourceOf: aLink ]
		  ifFalse: [ self targetOf: aLink ]
]

{ #category : 'private' }
MmdFlowchartLayout >> mainSizeOf: anExtent [

	^ self isHorizontal
		  ifTrue: [ anExtent x ]
		  ifFalse: [ anExtent y ]
]

{ #category : 'accessing' }
MmdFlowchartLayout >> nodeExtents: aDictionary [
	"Set the extent of each node, by id."

	nodeExtents := aDictionary
]

{ #category : 'accessing' }
MmdFlowchartLayout >> nodeGap: aNumber [

	nodeGap := aNumber
]

{ #category : 'layout' }
MmdFlowchartLayout >> orderLayers [
	"Order the vertices of each layer by the barycenter of their neighbours, sweeping down then up, and keep the order with the fewest crossings."

	| best bestCrossings |
	layers := layers collect: [ :each | self groupClusters: each ].
	self updateOrder.
	best := layers collect: [ :each | each copy ].
	bestCrossings := self crossings.
	1 to: 24 do: [ :iteration |
			| count |
			iteration odd
				ifTrue: [ 2 to: layers size do: [ :index | self sortLayer: index by: upper ] ]
				ifFalse: [ layers size - 1 to: 1 by: -1 do: [ :index | self sortLayer: index by: lower ] ].
			count := self crossings.
			count < bestCrossings ifTrue: [
					best := layers collect: [ :each | each copy ].
					bestCrossings := count ] ].
	layers := best.
	self updateOrder
]

{ #category : 'private' }
MmdFlowchartLayout >> pathOf: aVertex [
	"Answer the subgraphs aVertex is in, outermost first. A dummy vertex is in the subgraphs both ends of its link are in."

	| link sourcePath targetPath common |
	(self isDummy: aVertex) ifFalse: [ ^ clusterPaths at: aVertex ifAbsent: [ #(  ) ] ].
	link := aVertex first.
	sourcePath := self pathOf: (self sourceOf: link).
	targetPath := self pathOf: (self targetOf: link).
	common := 0.
	[ common < (sourcePath size min: targetPath size) and: [ (sourcePath at: common + 1) == (targetPath at: common + 1) ] ]
		whileTrue: [ common := common + 1 ].
	^ sourcePath first: common
]

{ #category : 'private' }
MmdFlowchartLayout >> placeLayer: aLayer towards: neighbourDictionaries [
	"Move each vertex of aLayer towards the average position of its neighbours, keeping the order and the separations: I average the placement packed from the left and the one packed from the right, which both keep them."

	| desired fromLeft fromRight |
	aLayer isEmpty ifTrue: [ ^ self ].
	desired := aLayer collect: [ :vertex |
			           | others |
			           others := neighbourDictionaries inject: OrderedCollection new into: [ :all :each |
					                     all
						                     addAll: (each at: vertex ifAbsent: [ #(  ) ]);
						                     yourself ].
			           others
				           ifEmpty: [ cross at: vertex ]
				           ifNotEmpty: [ (others inject: 0 into: [ :sum :each | sum + (cross at: each) ]) / others size ] ].
	fromLeft := desired copy.
	2 to: aLayer size do: [ :index |
			fromLeft
				at: index
				put:
				((fromLeft at: index) max: (fromLeft at: index - 1) + (self separationBetween: (aLayer at: index - 1) and: (aLayer at: index))) ].
	fromRight := desired copy.
	aLayer size - 1 to: 1 by: -1 do: [ :index |
			fromRight
				at: index
				put:
				((fromRight at: index) min:
					 (fromRight at: index + 1) - (self separationBetween: (aLayer at: index) and: (aLayer at: index + 1))) ].
	aLayer withIndexDo: [ :vertex :index | cross at: vertex put: (fromLeft at: index) + (fromRight at: index) / 2 ]
]

{ #category : 'private' }
MmdFlowchartLayout >> pointAt: aCross main: aMain [
	"Answer the point of the drawing at these positions across and along the flow."

	flowchart direction = #TB ifTrue: [ ^ aCross @ aMain ].
	flowchart direction = #BT ifTrue: [ ^ aCross @ aMain negated ].
	flowchart direction = #LR ifTrue: [ ^ aMain @ aCross ].
	^ aMain negated @ aCross
]

{ #category : 'private' }
MmdFlowchartLayout >> pointOf: aVertex [

	^ (self pointAt: (cross at: aVertex) main: (main at: aVertex)) asFloatPoint
]

{ #category : 'accessing' }
MmdFlowchartLayout >> rankGap: aNumber [

	rankGap := aNumber
]

{ #category : 'layout' }
MmdFlowchartLayout >> resolveLinkEnds [
	"Choose the node that stands for each end of each link: the node itself, or the node of a subgraph whose rank is the nearest to the other end. Drop the links whose two ends are the same node, and note those going up as reversed."

	| nearest |
	nearest := [ :anId :aRank | (self idsOf: anId) detectMin: [ :each | ((ranks at: each) - aRank) abs ] ].
	linkEnds := IdentityDictionary new.
	self layoutLinks do: [ :link |
			| source target |
			source := (self isSubgraphEnd: link source)
				          ifTrue: [
				          nearest
					          value: link source
					          value: ((self idsOf: link target) inject: 0 into: [ :max :each | max max: (ranks at: each) ]) ]
				          ifFalse: [ link source ].
			target := (self isSubgraphEnd: link target)
				          ifTrue: [ nearest value: link target value: (ranks at: source) ]
				          ifFalse: [ link target ].
			linkEnds at: link put: {
					source.
					target } ].
	activeLinks := self layoutLinks select: [ :each | (ranks at: (self sourceOf: each)) ~= (ranks at: (self targetOf: each)) ].
	reversedLinks := IdentitySet withAll:
		                 (activeLinks select: [ :each | (ranks at: (self sourceOf: each)) > (ranks at: (self targetOf: each)) ])
]

{ #category : 'private' }
MmdFlowchartLayout >> routeLoop: aLink [
	"Route a link from a node to itself as a loop on the right side of the node."

	| center extent top bottom labelExtent |
	center := centers at: aLink source.
	extent := nodeExtents at: aLink source.
	top := center + (extent x / 2 @ (extent y / 4) negated).
	bottom := center + (extent x / 2 @ (extent y / 4)).
	routes at: aLink put: {
			top.
			(top + (24 @ 0)).
			(bottom + (24 @ 0)).
			bottom }.
	labelExtent := labelExtents at: aLink ifAbsent: [ 0 @ 0 ].
	labelCenters at: aLink put: center + (extent x / 2 + 28 + (labelExtent x / 2) @ 0)
]

{ #category : 'results' }
MmdFlowchartLayout >> routeOf: aLink [
	"Answer the points aLink goes through, from the border of its source to the border of its target, or an empty collection if I did not route it."

	^ routes at: aLink ifAbsent: [ #(  ) ]
]

{ #category : 'private' }
MmdFlowchartLayout >> separationBetween: aVertex and: anotherVertex [
	"Answer the least distance between the centers of two neighbour vertices of a layer, across the flow: half of each, a gap, and the padding of the subgraphs that one is in and not the other."

	| gap pathA pathB common |
	gap := ((self isDummy: aVertex) or: [ self isDummy: anotherVertex ])
		       ifTrue: [ nodeGap / 2 ]
		       ifFalse: [ nodeGap ].
	pathA := self pathOf: aVertex.
	pathB := self pathOf: anotherVertex.
	common := 0.
	[ common < (pathA size min: pathB size) and: [ (pathA at: common + 1) == (pathB at: common + 1) ] ] whileTrue: [
		common := common + 1 ].
	^ (self crossSizeOf: (self extentOf: aVertex)) / 2 + ((self crossSizeOf: (self extentOf: anotherVertex)) / 2) + gap
	  + (pathA size + pathB size - (2 * common) * clusterPadding)
]

{ #category : 'private' }
MmdFlowchartLayout >> sortLayer: anIndex by: neighbours [
	"Sort the layer at anIndex by the average position of the neighbours of its vertices in the next layer up or down. A vertex without neighbours keeps its position."

	| layer barycenters |
	layer := layers at: anIndex.
	barycenters := Dictionary new.
	layer withIndexDo: [ :vertex :index |
			| others |
			others := neighbours at: vertex ifAbsent: [ #(  ) ].
			barycenters
				at: vertex
				put:
				(others ifEmpty: [ index ] ifNotEmpty: [ (others inject: 0 into: [ :sum :each | sum + (order at: each) ]) / others size ]) ].
	layer := (layer asArray withIndexCollect: [ :vertex :index | vertex -> index ]) asSortedCollection: [ :a :b |
			         | barycenterA barycenterB |
			         barycenterA := barycenters at: a key.
			         barycenterB := barycenters at: b key.
			         barycenterA < barycenterB or: [ barycenterA = barycenterB and: [ a value <= b value ] ] ].
	layers at: anIndex put: (self groupClusters: (layer collect: [ :each | each key ]) asOrderedCollection).
	(layers at: anIndex) withIndexDo: [ :vertex :index | order at: vertex put: index ]
]

{ #category : 'private' }
MmdFlowchartLayout >> sourceOf: aLink [
	"Answer the node that stands for the source of aLink, once ranked."

	^ (linkEnds at: aLink) first
]

{ #category : 'private' }
MmdFlowchartLayout >> targetOf: aLink [
	"Answer the node that stands for the target of aLink, once ranked."

	^ (linkEnds at: aLink) second
]

{ #category : 'accessing' }
MmdFlowchartLayout >> titleExtents: aDictionary [
	"Set the extent of the title of each subgraph, by subgraph."

	titleExtents := aDictionary
]

{ #category : 'accessing' }
MmdFlowchartLayout >> titleHeight [
	"Answer the space for the title of a subgraph, above its nodes."

	^ titleHeight
]

{ #category : 'private' }
MmdFlowchartLayout >> updateOrder [

	order := Dictionary new.
	layers do: [ :layer | layer withIndexDo: [ :vertex :index | order at: vertex put: index ] ]
]

{ #category : 'private' }
MmdFlowchartLayout >> upperOf: aLink [

	^ (reversedLinks includes: aLink)
		  ifTrue: [ self targetOf: aLink ]
		  ifFalse: [ self sourceOf: aLink ]
]
