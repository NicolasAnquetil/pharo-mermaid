# Mermaid for Pharo

A model of [Mermaid](https://mermaid.js.org) diagrams for Pharo, their parser, and a [Bloc](https://github.com/pharo-graphics/Bloc) view of flowcharts.

- **Class diagrams** (`classDiagram`): parsed into `MmdClassDiagram`.
- **Flowcharts** (`flowchart` / `graph`): parsed into `MmdFlowchart` and drawn with Bloc, with zoom and pan.

## Loading

```smalltalk
Metacello new
	baseline: 'Mermaid';
	repository: 'github://NicolasAnquetil/pharo-mermaid:master/src';
	load.
```

Groups: `Core` (model and parser, no graphics), `BlocView` (the Bloc view; loads Bloc from its `dev` branch), `CoreTests`, `Tests`, and `default` (everything).

## Usage

```smalltalk
(MmdFlowchart parse: 'flowchart TD
    A[Start] --> B{Is it?}
    B -->|Yes| C[OK]
    B -- No --> D[End]') openInSpace.
```

Inspecting an `MmdFlowchart` also shows it in a *Flowchart* tab. `MmdFlowchartElement example` opens a demo.

`MmdClassDiagram parse: aString` and `MmdFlowchart parse: aString` signal an `MmdParseError` with the line and column on invalid text.

## Flowchart support

- All node shapes: `[ ]` `( )` `([ ])` `[[ ]]` `[( )]` `(( ))` `((( )))` `> ]` `{ }` `{{ }}` `[/ /]` `[\ \]` `[/ \]` `[\ /]`
- Links `-->` `---` `-.->` `==>` `~~~`, longer variants, heads `<` `>` `o` `x`, labels `-->|text|` and `-- text -->`, chains and `&`
- Nested subgraphs, links to subgraphs, `direction`
- `classDef`, `class`, `:::` and `style` (fill, stroke, stroke-width, stroke-dasharray, color)

Not supported yet: the `@{ shape: … }` syntax, `linkStyle`, `click`, `accTitle`, `accDescr`.
