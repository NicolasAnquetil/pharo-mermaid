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

```smalltalk
(MmdClassDiagram parse: 'classDiagram
    Animal <|-- Duck
    Animal <|-- Fish
    Animal <|-- Zebra
    Animal : +int age
    Animal : +String gender
    Animal: +isMammal()
    Animal: +mate()
    class Duck{
        +String beakColor
        +swim()
        +quack()
    }
    class Fish{
        -int sizeInFeet
        -canEat()
    }
    class Zebra{
        +bool is_wild
        +run()
    }') openInSpace.
```

## Flowchart support

- All node shapes: `[ ]` `( )` `([ ])` `[[ ]]` `[( )]` `(( ))` `((( )))` `> ]` `{ }` `{{ }}` `[/ /]` `[\ \]` `[/ \]` `[\ /]`
- Links `-->` `---` `-.->` `==>` `~~~`, longer variants, heads `<` `>` `o` `x`, labels `-->|text|` and `-- text -->`, chains and `&`
- Nested subgraphs, links to subgraphs, `direction`
- `classDef`, `class`, `:::` and `style` (fill, stroke, stroke-width, stroke-dasharray, color)

Not supported yet: the `@{ shape: … }` syntax, `linkStyle`, `click`, `accTitle`, `accDescr`.
