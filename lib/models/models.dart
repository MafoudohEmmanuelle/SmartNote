class Dossier {
  String idDossier;
  String nomDossier;

  Dossier({
    required this.idDossier,
    required this.nomDossier,
  });

  Map<String, dynamic> toMap() {
    return {
      'idDossier': idDossier,
      'nomDossier': nomDossier,
    };
  }

  factory Dossier.fromMap(Map<String, dynamic> map) {
    return Dossier(
      idDossier: map['idDossier'],
      nomDossier: map['nomDossier'],
    );
  }
}

class Note {
  String idNote;
  String titre;
  String contenu;
  DateTime dateCreation;
  DateTime? dateModification;
  bool statutSynchro;
  String idCompte;          // FK to compte
  String? idDossier;        // FK to dossier
  String? nomDossier;       // convenience field

  Note({
    required this.idNote,
    required this.titre,
    required this.contenu,
    required this.dateCreation,
    this.dateModification,
    this.statutSynchro = false,
    required this.idCompte,
    this.idDossier,
    this.nomDossier,
  });

  Map<String, dynamic> toMap() {
    return {
      'idNote': idNote,
      'titre': titre,
      'contenu': contenu,
      'dateCreation': dateCreation.toIso8601String(),
      'dateModification': dateModification?.toIso8601String(),
      'statutSynchro': statutSynchro ? 1 : 0,
      'idCompte': idCompte,
      'idDossier': idDossier,
      'nomDossier': nomDossier,
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      idNote: map['idNote'],
      titre: map['titre'],
      contenu: map['contenu'] ?? "",
      dateCreation: DateTime.parse(map['dateCreation']),
      dateModification: map['dateModification'] != null
          ? DateTime.parse(map['dateModification'])
          : null,
      statutSynchro: map['statutSynchro'] == 1,
      idCompte: map['idCompte'],
      idDossier: map['idDossier'],
      nomDossier: map['nomDossier'],
    );
  }
}

class Media {
  String idMedia;
  String nomFichier;
  String typeFichier;
  String cheminAcces;
  int taille;
  String idNote; // FK to note

  Media({
    required this.idMedia,
    required this.nomFichier,
    required this.typeFichier,
    required this.cheminAcces,
    required this.taille,
    required this.idNote,
  });

  Map<String, dynamic> toMap() {
    return {
      'idMedia': idMedia,
      'nomFichier': nomFichier,
      'typeFichier': typeFichier,
      'cheminAcces': cheminAcces,
      'taille': taille,
      'idNote': idNote,
    };
  }

  factory Media.fromMap(Map<String, dynamic> map) {
    return Media(
      idMedia: map['idMedia'],
      nomFichier: map['nomFichier'],
      typeFichier: map['typeFichier'],
      cheminAcces: map['cheminAcces'],
      taille: map['taille'],
      idNote: map['idNote'],
    );
  }
}