import Foundation

struct LookReference: Identifiable {
    let name: String, instruction: String, tags: [String]
    var id: String { name }
    init(_ name: String, _ instruction: String, _ tags: String...) {
        self.name = name; self.instruction = instruction; self.tags = tags
    }
}
enum LooksLibrary {
    static let hair = [
        LookReference("Textured French crop","Keep a short, softly broken fringe. Scissor texture on top with a low, blended taper; preserve density near the temples.","Receding","Thinning","Straight","Short","Low","Diamond","Campus"),
        LookReference("Textured fringe","Keep a soft forward fringe with light point cutting. Avoid taking bulk from a sparse front.","Receding","Wavy","Medium","Moderate","Diamond","Heart"),
        LookReference("Caesar cut","Keep the short front textured and brushed forward; blend the sides without a high contrast line.","Receding","Thinning","Short","Low","Straight","Campus"),
        LookReference("Crew cut","Use a short graduated top with a gentle transition at the crown; agree the shortest guard first.","Short","Low","Round","Thick","Campus"),
        LookReference("Side part","Work with the natural part and a soft scissor taper. Keep the part narrow and the finish matte.","Medium","Moderate","Straight","Oval"),
        LookReference("Ivy League","Leave enough length at the front for a loose side sweep; taper around ears and nape.","Short","Moderate","Oval","Campus"),
        LookReference("Low taper","Keep fullness at the temples; start the fade low around ears and nape. Agree the top length separately.","Receding","Curly","Diamond","Moderate"),
        LookReference("Classic taper","Scissor-blend the sides to a soft nape, keeping a gradual contour around the temple.","Wavy","Medium","Low","Rectangle"),
        LookReference("Messy textured crop","Keep a short irregular top with light matte separation. Skip thinning shears on low-density areas.","Thinning","Receding","Wavy","Short","Low"),
        LookReference("Buzz cut","Trial a longer guard first and shorten in stages; agree an even neckline and keep the natural hairline.","Receding","Short","Low","Coily"),
        LookReference("Medium-length layers","Keep movement with longer layers and little weight removal at the hairline; shape around the ears.","Medium","Long","Curly","Wavy","Higher","Square")]
    static let beard = [
        LookReference("Clean shave","Use a lubricated razor with the grain and a light touch. Keep the sideburn transition soft.","Sparse","Clean","Low","Diamond"),
        LookReference("Light stubble","Start with a longer guard and aim for a light, even shadow. Follow the natural cheeks and keep the moustache clear of the lip.","Patchy","Short","Low","Diamond"),
        LookReference("Medium stubble","Try a mid stubble guard; blend the temples and gently tidy below the natural jaw.","Even","Short","Low","Oval"),
        LookReference("Short boxed beard","Keep the sides softly boxed and round the chin rather than extending it. Blend into the sideburns.","Even","Short","Diamond","Square"),
        LookReference("Natural short beard","Follow the natural cheek density. Keep a soft jaw outline with balanced sides and a level moustache edge.","Full","Short","Diamond","Heart"),
        LookReference("Goatee","Define gently around the mouth where growth is strongest; avoid making the chin tip too long.","Chin dominant","Short","Round"),
        LookReference("Full beard","Comb through before trimming. Preserve cheek fullness and shape the underside in small steps.","Full","Long","Heart","Triangle")]
    static let eyewear = [
        LookReference("Soft rectangular","Softer corners frame the cheekbones. Start near temple width, with modest lens depth and a medium rim.","Diamond","Oval","Round"),
        LookReference("Browline","An emphasized brow balances a narrow forehead. Check the heavier brow stays stable without pressure.","Diamond","Triangle"),
        LookReference("Round","A curved lens softens angular lines. Check lens diameter against the cheek while smiling.","Square","Rectangle"),
        LookReference("Square","Straight edges create structure. Keep the outer corners near temple width.","Round","Oval"),
        LookReference("Aviators","Test the double bridge and deeper lens against your cheeks. A thin rim reduces visual weight.","Heart","Rectangle"),
        LookReference("Wayfarer-style","A gently lifted corner gives definition. Compare a lighter acetate front with a thicker frame.","Triangle","Oval")]
    static func ranked(_ items: [LookReference], for tags: [String]) -> [LookReference] {
        let active = Set(tags)
        return items.enumerated().sorted { lhs,rhs in
            let a = active.intersection(lhs.element.tags).count, b = active.intersection(rhs.element.tags).count
            return a == b ? lhs.offset < rhs.offset : a > b
        }.map(\.element)
    }
    static func hairTags(_ p: StyleProfile, _ d: LooksData) -> [String] {
        [p.faceShape,d.hairline,d.density,d.texture,d.hairLength,d.maintenance,
         (p.occupation+" "+d.lifestyle).localizedCaseInsensitiveContains("university") ? "Campus" : ""]
    }
    static let hygiene = [
        ("Oral hygiene","Brush gently morning and evening, and clean between teeth with a method you can maintain."),
        ("Hair grooming","Comb gently, clean the comb and choose a wash schedule that feels comfortable."),
        ("Beard maintenance","Comb before trimming, start with a longer guard and oil the trimmer as directed."),
        ("Nail care","Trim straight across, smooth rough edges and keep tools clean and dry."),
        ("Lip care","Use a plain balm if comfortable, especially in dry weather."),
        ("Body hygiene","Wash after a sweaty workout, dry skin folds gently and change damp clothes."),
        ("Foot care","Dry between toes, change socks and air shoes between wears."),
        ("Clothing cleanliness","Check collars, cuffs and gym clothes; dry garments fully before storage."),
        ("Fragrance","Use sparingly and respect scent-free shared spaces."),
        ("Deodorant","Apply to clean, dry skin according to its label; stop a product that irritates."),
        ("Grooming equipment","Remove hair, clean attachments as directed and store only when dry.")]
    static let confidence = [
        ("Eye contact","Look at the speaker when comfortable and allow natural breaks."),
        ("Expression","Relax the jaw and use your natural expression; you can pause before replying."),
        ("Speaking","Practise a short introduction aloud. Slow down and finish one idea at a time."),
        ("Professional presentation","Lay out clean clothes and check fit sitting down before a presentation."),
        ("Body language","Stand comfortably, let the shoulders settle and leave others personal space."),
        ("Neatness","Prepare shoes, bag and the next day’s clothes the evening before."),
        ("Social etiquette","Listen through a full sentence, use names respectfully and check shared-space preferences.")]
    static let fragrance = [
        ("University","Fresh · aromatic","Try a small decant first; one light application suits shared classrooms."),
        ("Summer","Citrus · aquatic","Try a light citrus or watery scent. Avoid repeated application in the heat."),
        ("Winter","Woody · spicy","Sample a soft wood or mild spice on a cool day; start lightly indoors."),
        ("Gym","Fresh · aquatic","Clean kit and deodorant usually suffice. Choose scent-free in close training spaces."),
        ("Casual outings","Aromatic · citrus","Try a small versatile bottle or sample first and compare after dry-down."),
        ("Formal occasions","Woody · spicy","A restrained wood or spice works at close range. Apply early and let it settle.")]
}
