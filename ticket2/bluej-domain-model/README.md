# CineTicket domain model (BlueJ)

This is a small, dependency-free BlueJ project that represents the core domain classes in the CineTicket application.

For the submission-ready domain model, open `DomainModel.svg`. It shows populated class compartments, inline status values, and multiplicities at both ends of each relationship. `DomainModel.puml` is the editable PlantUML source. The SVG is stored beside the BlueJ classes for easy access.

For a code-aligned class diagram of the backend entity package, open `ImplementationClassDiagram.svg`; its editable source is `ImplementationClassDiagram.puml`. This version follows the actual JPA fields and inheritance and does not add conceptual entity methods that are absent from the source code.

The model focuses on cinemas, rooms, seats, movies, genres, showtimes, bookings, payments, and tickets. It omits Spring/JPA annotations so the classes can be opened directly as a standalone BlueJ project. Operations in the diagram describe domain behavior; the running application may implement them across controllers and services.
