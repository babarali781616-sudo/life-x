'use strict';
globalThis.ColourCatalogue = (() => {
  const groups = ['Essential neutrals','Everyday colours','Statement colours','Formal colours','Summer colours','Winter colours','Eastern clothing colours','Accessory colours','Alternative colours'];
  // Name, sRGB, colour temperature, palette groups, compatible garments, pairings, occasions.
  const rows = [
    ['White','FFFFFF','neutral','01346','Oxford shirt, sneakers, cotton kurta','Navy blue, Light olive, Charcoal','University, everyday, formal'],
    ['Off-white','F5F2EA','neutral','0146','Linen shirt, kurta, chinos','Chocolate brown, Sage green, Deep teal','University, Eid, everyday'],
    ['Ivory','F3E9D2','warm','0346','Kurta, dress shirt, waistcoat','Chocolate brown, Forest green, Camel','Eid, weddings, formal'],
    ['Cream','F1E3C4','warm','013456','Shalwar kameez, trousers, knit','Dark brown, Burgundy, Sage green','Family gatherings, university'],
    ['Beige','D4BE9C','warm','01467','Chinos, overshirt, bag','Navy blue, Deep teal, White','University, everyday'],
    ['Camel','B88B60','warm','0157','Overcoat, belt, sweater','Navy blue, Cream, Forest green','Winter outings, formal'],
    ['Navy blue','243650','cool','0134567','Polo, blazer, trousers, waistcoat','Beige, White, Light blue','University, formal, weddings'],
    ['Black','161719','neutral','0357','Dress shoes, jacket, belt','White, Charcoal, Silver','Formal, evenings'],
    ['Charcoal','414449','cool','013567','T-shirt, sweater, suit, glasses','Cream, White, Olive green','University, formal, evenings'],
    ['Olive green','70734C','warm','1256','Chinos, field jacket, kurta','White, Charcoal, Off-white','Everyday, family gatherings'],
    ['Sage green','A5B39A','neutral','146','Linen kurta, Oxford shirt, polo','Cream, Stone grey, Navy blue','University, Eid, everyday'],
    ['Forest green','284F40','neutral','2356','Sweater, waistcoat, knitted tie','Cream, Camel, Chocolate brown','Weddings, winter evenings'],
    ['Burgundy','79394A','cool','2356','Sweater, tie, velvet waistcoat','White, Charcoal, Navy blue','Formal, weddings, evenings'],
    ['Maroon','733634','warm','2356','Kurta, sweater, scarf','Cream, Camel, Dark brown','Eid, family gatherings'],
    ['Chocolate brown','553D32','warm','013567','Trousers, loafers, bag','Off-white, Dusty blue, Cream','Everyday, university, formal'],
    ['Rust','AD5D3E','warm','258','Overshirt, knit, pocket square','Navy blue, Cream, Olive green','Casual outings, family gatherings'],
    ['Deep teal','216569','cool','12356','Shirt, knit, waistcoat','Beige, Stone grey, Cream','University, Eid, evenings'],
    ['Dusty blue','8CA7B9','cool','146','Shirt, shalwar kameez, knit','Chocolate brown, Navy blue, White','University, everyday'],
    ['Light blue','B7D4E7','cool','1346','Cotton shirt, polo, kurta','Navy blue, Cool grey, Chocolate brown','Formal, university'],
    ['Light beige','E2D4BC','warm','046','Chinos, linen jacket','Navy blue, Sage green, Rust','Summer, everyday'],
    ['Stone grey','B8B6AD','neutral','0146','Trousers, linen suit','Deep teal, White, Navy blue','University, summer formal'],
    ['Light olive','A3A27D','warm','146','Chinos, straight trousers','White, Off-white, Navy blue','University, everyday'],
    ['Dark olive','484D34','warm','056','Coat, winter kurta','Cream, Camel, White','Winter, everyday'],
    ['Cool grey','A8AEB8','cool','0137','Suit, trousers, knit','Navy blue, Burgundy, Silver','Formal, university'],
    ['Muted lavender','C4BACC','cool','248','Shirt, scarf, pocket square','Cool grey, Navy blue, White','Spring, family gatherings'],
    ['Cobalt','2455C3','cool','28','Overshirt, scarf, tie','White, Charcoal, Stone grey','Outings, evenings'],
    ['Coral','EE876F','warm','248','Polo, pocket square, kurta','Light beige, Ivory, Deep teal','Summer, Eid'],
    ['Butter yellow','F1DA97','warm','248','Polo, summer knit','Sage green, Ivory, Light blue','Summer, university'],
    ['Emerald','14795F','cool','238','Velvet waistcoat, scarf','Black, White, Silver','Weddings, evenings'],
    ['Plum','654762','cool','258','Knit, tie, jacket','Cool grey, Charcoal, Ivory','Winter evenings, formal'],
    ['Peach','F3BEA1','warm','248','Shirt, scarf, kurta','Cream, Light olive, Warm beige','Summer, family gatherings'],
    ['Warm beige','C6AA86','warm','017','Chinos, shoes, bag','Navy blue, Off-white, Rust','Everyday, university'],
    ['Dark brown','412F26','warm','03567','Waistcoat, chappal, loafers','Cream, Light blue, Forest green','Formal, Eid'],
    ['Matte brown','664D41','warm','7','Eyeglasses, belt, bag','Ivory, Dusty blue, Sage green','University, everyday'],
    ['Medium brown','875D41','warm','7','Loafers, glasses, belt','Light blue, Beige, Navy blue','University, formal'],
    ['Silver','B9C0C6','cool','378','Watch, ring, eyewear','Charcoal, Light blue, Burgundy','Everyday, formal'],
    ['Gold','B7954B','warm','378','Watch, ring, cufflinks','Forest green, Cream, Maroon','Weddings, Eid'],
    ['Gunmetal','505961','cool','37','Sunglasses, watch, buckle','Navy blue, Cool grey, White','University, formal'],
    ['Tortoiseshell','744A2B','warm','78','Frame, watch strap, accessory','Sage green, Cream, Deep teal','University, everyday'],
    ['Raspberry','BE4671','cool','28','Scarf, tie, sweater','Cool grey, Deep teal, White','Family gatherings, evenings'],
    ['Aqua','6BCDC2','warm','248','Summer shirt, pocket square','Ivory, Beige, Coral','Summer, outings']
  ];
  const colours=rows.map(([name,rgb,temp,sets,garments,pairs,occasions])=>({name,hex:'#'+rgb,temp,groups:[...sets].map(i=>groups[+i]),garments,pairs:pairs.split(', '),occasions}));
  const byName=Object.fromEntries(colours.map(c=>[c.name,c]));
  const seasons=[
    ['Light Spring','warm','Light','Clear','Low','Peach,Butter yellow','Aqua,Light blue','Ivory,Light beige','Coral','Deep teal','Light cotton polo and ivory chinos','Fine warm acetate','Pale gold or tan leather'],
    ['True Spring','warm','Medium','Clear','Medium','Coral,Butter yellow','Aqua,Sage green','Cream,Warm beige','Peach','Deep teal','Coral polo and warm beige chinos','Honey tortoiseshell','Brushed gold, camel leather'],
    ['Bright Spring','warm','Medium','Vibrant','High','Aqua,Coral','Emerald,Butter yellow','Ivory,Navy blue','Cobalt','Rust','Clear aqua shirt under a navy layer','Glossy warm acetate','Polished gold, bright silk'],
    ['Light Summer','cool','Light','Soft','Low','Light blue,Muted lavender','Dusty blue,Sage green','Cool grey,Off-white','Raspberry','Peach','Pale blue Oxford and cool grey trousers','Translucent cool grey','Satin silver, cool taupe'],
    ['True Summer','cool','Medium','Soft','Medium','Dusty blue,Muted lavender','Light blue,Plum','Cool grey,Navy blue','Raspberry','Warm beige','Dusty blue shirt and soft navy trousers','Smoky blue acetate','Brushed silver, navy leather'],
    ['Soft Summer','cool','Medium','Muted','Low','Dusty blue,Sage green','Muted lavender,Plum','Stone grey,Charcoal','Burgundy','Camel','Muted sage shirt with stone trousers','Smoky matte grey','Pewter, soft grey suede'],
    ['Soft Autumn','warm','Medium','Muted','Low','Sage green,Camel','Light olive,Peach','Beige,Chocolate brown','Rust','Dusty blue','Light olive kurta and beige straight trousers','Matte brown acetate','Antique gold, soft brown leather'],
    ['True Autumn','warm','Medium','Rich','Medium','Rust,Olive green','Forest green,Maroon','Camel,Cream','Gold','Deep teal','Rust overshirt with warm olive trousers','Warm tortoiseshell','Bronze, medium brown leather'],
    ['Deep Autumn','warm','Deep','Rich','High','Chocolate brown,Forest green','Dark olive,Maroon','Dark brown,Camel','Rust','Deep teal','Forest knit over cream with brown trousers','Deep brown acetate','Antique gold, dark brown leather'],
    ['Deep Winter','cool','Deep','Rich','High','Deep teal,Burgundy','Forest green,Plum','Black,Charcoal','Emerald','Coral','Deep teal shirt under a charcoal coat','Dark charcoal frames','Gunmetal, black leather'],
    ['True Winter','cool','Medium','Clear','High','Cobalt,Raspberry','Deep teal,Burgundy','White,Black','Emerald','Butter yellow','Cobalt shirt with black formal trousers','Black or silver frames','Polished silver, black leather'],
    ['Bright Winter','cool','Medium','Vibrant','High','Cobalt,Emerald','Raspberry,Aqua','White,Navy blue','Raspberry','Coral','Emerald accent over crisp white and navy','Defined dark rims','Bright silver, glossy enamel']
  ].map(([name,temp,depth,intensity,contrast,primary,secondary,neutral,accent,complement,example,frames,accessories])=>({name,temp,depth,intensity,contrast,primary:primary.split(','),secondary:secondary.split(','),neutral:neutral.split(','),accent:[accent],complement:[complement],example,frames,accessories}));
  const roles=['Top','Trousers','Layer','Shoes','Belt','Watch','Glasses','Bag'];
  const seeds=[
    ['White shirt & olive chinos','White','Light olive','Navy blue','White','Oxford shirt','Chinos','Sneakers'],
    ['Navy polo & beige trousers','Navy blue','Beige','Cream','Medium brown','Polo','Straight trousers','Loafers'],
    ['Charcoal tee & cream trousers','Charcoal','Cream','Sage green','White','T-shirt','Trousers','Sneakers'],
    ['Light blue shirt & navy trousers','Light blue','Navy blue','Charcoal','Medium brown','Dress shirt','Formal trousers','Derbies'],
    ['Off-white linen & chocolate trousers','Off-white','Chocolate brown','Light beige','Matte brown','Linen shirt','Straight trousers','Loafers'],
    ['Deep teal shirt & beige chinos','Deep teal','Beige','Navy blue','Medium brown','Button-down','Chinos','Loafers'],
    ['Sage kurta & cream trousers','Sage green','Cream','Dark olive','Dark brown','Kurta','Straight trousers','Peshawari chappal'],
    ['Cream shalwar kameez & brown waistcoat','Cream','Cream','Dark brown','Medium brown','Kameez','Shalwar','Khussa'],
    ['Burgundy sweater & charcoal trousers','White','Charcoal','Burgundy','Black','Oxford shirt','Trousers','Derbies'],
    ['Charcoal sweater & olive trousers','White','Olive green','Charcoal','Chocolate brown','Oxford shirt','Straight trousers','Loafers']
  ];
  const weather={
    Summer:{names:['White','Cream','Light beige','Stone grey','Light olive','Sage green','Dusty blue','Navy blue','Muted lavender'],note:'Try cotton lawn, open-weave cotton or linen with air around the body. Navy can work in a light fabric. Check pale cloth for opacity in daylight.'},
    Winter:{names:['Charcoal','Navy blue','Burgundy','Chocolate brown','Camel','Forest green','Cream','Dark olive','Deep teal'],note:'Try brushed cotton, wool blends and textured khaddar. Compare the shirt and outer layer together in the light where you wear them.'},
    Monsoon:{names:['Deep teal','Olive green','Navy blue','Dusty blue','Stone grey','Charcoal'],note:'Try airy, quick-drying cloth. Test a hidden damp patch for darkening, transparency and colour transfer. Keep hems clear of rainwater.'}
  };
  const modes=['Monochromatic','Analogous','Complementary','Split-complementary','Triadic','Neutral-based','High-contrast','Low-contrast','Tonal'];
  const comparisons=[['White','Ivory'],['Black','Navy blue'],['Olive green','Sage green'],['Burgundy','Maroon'],['Silver','Gold'],['Warm beige','Cool grey'],['Dusty blue','Cobalt']];
  return {groups,colours,byName,seasons,roles,seeds,weather,modes,comparisons};
})();
