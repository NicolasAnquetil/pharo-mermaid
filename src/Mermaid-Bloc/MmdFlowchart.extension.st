Extension { #name : 'MmdFlowchart' }

{ #category : '*Mermaid-Bloc' }
MmdFlowchart >> asElement [
	"Answer a Bloc element that draws me."

	^ MmdFlowchartElement flowchart: self
]

{ #category : '*Mermaid-Bloc' }
MmdFlowchart >> asZoomableElement [
	"Answer a Bloc element that draws me and that the user can zoom with the wheel and pan by dragging."

	^ BlZoomAndPanElement new
		  background: Color white;
		  constraintsDo: [ :layoutConstraints |
				  layoutConstraints horizontal matchParent.
				  layoutConstraints vertical matchParent ];
		  fitInsets: (BlInsets all: 20);
		  contentElement: self asElement;
		  yourself
]

{ #category : '*Mermaid-Bloc' }
MmdFlowchart >> inspectionFlowchart: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Flowchart'>
	^ (aBuilder instantiate: SpBlocPresenter)
		  blocElement: self asZoomableElement;
		  yourself
]

{ #category : '*Mermaid-Bloc' }
MmdFlowchart >> openInSpace [
	"Open me in a window, where I can be zoomed and panned."

	| element space |
	element := self asZoomableElement.
	space := BlSpace new.
	space title: (title ifNil: [ 'Mermaid flowchart' ]).
	space extent: ((element contentElement drawingExtent + 40 max: 300 @ 200) min: 1200 @ 900).
	space root addChild: element.
	space show.
	^ space
]
