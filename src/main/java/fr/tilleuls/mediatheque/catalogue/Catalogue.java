package fr.tilleuls.mediatheque.catalogue;

import fr.tilleuls.mediatheque.model.Document;

import java.text.Normalizer;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Optional;

/**
 * Le catalogue des documents de la médiathèque.
 */
public class Catalogue {

    private final List<Document> documents = new ArrayList<>();
    private final List<DocumentNormalise> documentsNormalises = new ArrayList<>();

    private record DocumentNormalise(Document document, String titreNormalise) {
    }

    public synchronized void ajouter(Document document) {
        documents.add(document);
        documentsNormalises.add(new DocumentNormalise(document, sansAccents(document.titre())));
    }

    public Optional<Document> parCode(String code) {
        final List<Document> copie;
        synchronized (this) {
            copie = new ArrayList<>(documents);
        }
        return copie.stream()
                .filter(document -> document.code().equals(code))
                .findFirst();
    }

    /**
     * Recherche par titre, sans tenir compte des majuscules ni des accents.
     *
     * @return au plus {@code maximum} documents, dans l'ordre du catalogue
     */
    public List<Document> rechercherParTitre(String texte, int maximum) {
        final List<DocumentNormalise> copie;
        synchronized (this) {
            copie = new ArrayList<>(documentsNormalises);
        }
        String recherche = sansAccents(texte);
        List<Document> resultats = new ArrayList<>();
        for (DocumentNormalise entree : copie) {
            if (entree.titreNormalise().contains(recherche)) {
                resultats.add(entree.document());
                if (resultats.size() == maximum) {
                    break;
                }
            }
        }
        return resultats;
    }

    public int taille() {
        return documents.size();
    }

    static String sansAccents(String texte) {
        return Normalizer.normalize(texte, Normalizer.Form.NFD)
                .replaceAll("\\p{M}", "")
                .toLowerCase(Locale.ROOT);
    }
}
