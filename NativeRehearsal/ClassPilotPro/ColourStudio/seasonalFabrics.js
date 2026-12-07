'use strict';
// Illustrative ranges for finished apparel cloth. GSM is mass per square metre.
globalThis.FabricBook=(()=>{
 const rows=[
 // name | season | texture family | GSM | air/warmth/dry speed/crease recovery/wear (1–5) | fibre-care family | cost | garments | handle | benefit | trade-off | shopping check
 'Cotton poplin|Summer|plain|85–145|41334|cotton|Low–mid|Shirts, kameez|Smooth, crisp surface with a fine crosswise rib|A crisp collar with little bulk|Pale cloth can show through|Hold one layer over a patterned label in daylight.',
 'Linen|Summer|slub|115–210|51425|linen|Mid–high|Shirts, trousers, kurta|Cool dry handle with irregular long slubs|Air moves easily through a loose weave|Deep creases form at the elbow|Scrunch a corner and check the fibre label for flax.',
 'Cotton-linen blend|Summer|slub|110–200|51334|linen|Low–mid|Camp shirts, chinos, kurta|Softer than crisp pure linen with occasional slubs|Balances ventilation and softness|Higher cotton content slows drying|Compare the percentages and rubbing feel of two swatches.',
 'Lightweight Oxford cotton|Summer|basket|115–165|41334|cotton|Low–mid|Button-downs, campus shirts|Tiny two-colour basket squares|Comfortable structure for a button-down|A dense weave traps more heat|Look closely for paired yarns crossing a finer yarn.',
 'Chambray|Summer|plain|100–155|41334|cotton|Low–mid|Shirts, overshirts|Blue face with white specks and soft drape|Denim-like colour in a lighter shirt|Dark dyes can transfer|Inspect the reverse for plain crossings instead of denim diagonals.',
 'Seersucker|Summer|ripple|90–155|51444|cotton|Mid|Shirts, summer suits|Alternating smooth and puckered channels|Raised bands leave space against skin|Puckers can catch on a rough strap|Gently tension the fabric and check that ridges return.',
 'Lightweight cotton twill|Summer|twill|145–220|31335|cotton|Low–mid|Summer chinos, casual trousers|Fine diagonal ribs with a flexible hand|Good abrasion resistance for commuting|Dense versions feel warm|Check the diagonal rib and bend two layers at the knee.',
 'Piqué cotton|Summer|pique|150–230|41334|cotton|Low–mid|Polos, collared tees|Raised waffle-like cells on the face|Texture supports a polo collar|Overdrying can shrink the length|Stretch a ribbed cuff and see whether it springs back.',
 'Jersey cotton|Summer|knit|120–195|41233|knitcotton|Low|Tees, Henleys|Smooth vertical V loops with crosswise stretch|Soft for movement and layering|Thin cloth may cling or twist|Lay it flat and check that the side seam follows the grain.',
 'Lawn|Summer|plain|65–110|51523|cotton|Low–mid|Kameez, kurta, summer shirts|Fine smooth yarn with a cool, light hand|Very little weight in humid heat|A lining may cancel the cooling benefit|Check one layer in backlight and test the seam edge.',
 'Lightweight wash-and-wear|Summer|plain|95–155|31544|blend|Low–mid|Daily kameez, travel trousers|Smooth, flowing blended suiting|Fast drying and easy crease recovery|High synthetic content can feel clammy|Check blend percentages and compare air passage through one layer.',
 'Wool|Winter|wool|220–450|34245|wool|Mid–high|Coats, trousers, blazers|Springy crimp with a soft nap or firm surface|Traps air while buffering moisture|Coarser fibres may itch at the neck|Check the fibre label and hold against the inner wrist.',
 'Merino wool|Winter|knit|140–260|44343|wool|High|Base layers, fine sweaters|Fine, smooth elastic loops|Warm for its low bulk|Thin elbows can wear through|Check loop density and look for reinforcing at wear points.',
 'Wool blend|Winter|wool|200–430|34344|wool|Mid|Waistcoats, blazers, overcoats|Springy fabric with a variable nap|Lower price or greater abrasion resistance|Low wool content changes warmth and feel|Read wool percentage and inspect both face and reverse.',
 'Cashmere|Winter|nap|150–300|44342|wool|Premium|Fine sweaters, scarves|Fine, soft halo around the yarn|High warmth with little bulk|Friction can cause pilling|Inspect knit density and fibre label rather than softness alone.',
 'Cotton-rich fine knit|Winter|knit|190–320|33234|knitcotton|Low–mid|Crew-necks, cardigans|Soft smooth loops with a heavier drape|Affordable alternative to cashmere for mild days|Less warm at the same weight|Compare recovery at the cuff and inspect the shoulder seam.',
 'Flannel|Winter|checks|140–270|33234|cotton|Low–mid|Winter shirts, overshirts|Brushed face, often checked|Comfortable insulating layer over a tee|A heavy nap can pill|Look at the nap in raking light and verify cotton or wool content.',
 'Corduroy|Winter|wale|220–380|23245|cotton|Mid|Trousers, shirts, jackets|Parallel cut-pile ridges called wales|Warm texture and robust wear|Pressure can flatten the pile|Run a hand both directions and inspect pile at the knees.',
 'Fleece|Winter|nap|170–350|34543|synthetic|Low–mid|Mid layers, gym jackets|Lofty brushed pile on a knit base|Dries quickly after activity|Open fleece lets wind through|Check the reverse knit and rub lightly for loose fibres.',
 'Heavyweight cotton|Winter|basket|220–380|23135|cotton|Low–mid|Oxford shirts, chore jackets|Dense, substantial yarns with structure|Durable and easy to layer|Heavy when soaked|Fold two layers and assess bulk at a cuff.',
 'Denim|Winter|twill|280–450|23135|denim|Low–mid|Jeans, jackets|Firm indigo warp with a pale reverse|Long wear through the seat and knees|Dark indigo can rub off|Check the diagonal face and dye transfer with permission.',
 'Tweed|Winter|herringbone|280–480|34245|wool|Mid–high|Blazers, coats, waistcoats|Nubby flecks or herringbone diagonals|Texture hides minor wear|Coarse yarn can scratch bare skin|Inspect loose floats at pockets and test with your base layer.',
 'Knitwear|Winter|cable|180–380|34333|wool|Variable|Cardigans, sweater vests|Interlocking loops, sometimes cabled|Stretches over a shirt|Heavy knits can sag if hung|Check composition and cuff recovery. Fibre determines washing.',
 'Thermal fabric|Winter|pique|150–290|34343|blend|Low–mid|Base tops, leggings|Fine rib or waffle pockets next to skin|Low-profile insulation|Cotton-rich versions retain sweat|Check inner surface, stretch recovery and labelled composition.',
 'Medium-weight cotton|Transitional|plain|150–230|32334|cotton|Low–mid|Shirts, light jackets|Smooth, fuller plain weave|Practical across cool mornings and warm afternoons|Can take overnight to dry|Layer over a tee and confirm elbow mobility.',
 'Cotton twill|Transitional|twill|180–290|32335|cotton|Low–mid|Chinos, overshirts|Visible diagonal line and moderate drape|Holds a trouser shape well|Tight weaves feel warm on long walks|Trace the diagonal and test knee recovery.',
 'Lightweight knitwear|Transitional|knit|125–210|43333|knitcotton|Low–mid|Vests, cardigans, polos|Fine loops with a fluid hand|Packs into a university bag|May snag against zips|Hold to light and inspect for irregular holes.',
 'French terry|Transitional|loops|190–320|33234|knitcotton|Low–mid|Sweatshirts, casual trousers|Smooth face and uncut loops inside|Comfortable between gym and class|Cotton loops retain moisture|Turn a cuff back and look for intact loops.',
 'Medium-weight denim|Transitional|twill|230–330|32235|denim|Low–mid|Straight jeans, trucker jackets|Diagonal twill with a softer bend|A versatile removable layer|More drying time than chambray|Bend the cuff with two fingers and check the reverse.',
 'Cotton blend|Transitional|basket|110–240|33344|blend|Low–mid|Shirts, trousers, kurta|Handle changes with the second fibre|Can improve recovery or reduce cost|Properties vary widely by blend|Read fibre percentages and test stretch in both directions.',
 'Khaddar|Winter|slub|180–320|33234|cotton|Low–mid|Winter kameez, kurta, waistcoat|Textured, uneven yarns and a substantial hand|Warm for a cotton Eastern outfit|Some lengths shrink on first washing|Inspect consistency and ask for a wash-test offcut.',
 'Winter wash-and-wear|Winter|twill|165–275|23445|blend|Low–mid|Winter shalwar kameez, waistcoat|Smooth, denser cloth with a soft fall|Low-maintenance for repeated campus wear|Dense blends can trap sweat|Compare opacity, label and thickness against summer weight.'
 ];
 const care={
 cotton:['Absorbs moisture and dries at a rate set by thickness.','Wash similar colours on the label cycle. Reshape damp and line-dry in shade.'],
 linen:['Absorbs moisture and releases it well in an open weave.','Use a gentle labelled cycle and smooth while damp. Test shrinkage on an offcut.'],
 knitcotton:['Cotton loops absorb sweat and may stay damp against skin.','Wash inside out. Reshape and dry flat to avoid twist or length growth.'],
 wool:['Crimp holds insulating air and buffers water vapour.','Air between wears. Follow the wool or dry-clean label and dry knits flat.'],
 blend:['Moisture behaviour depends on the cotton-to-synthetic ratio.','Follow the most delicate fibre on the label. Test a low iron inside.'],
 synthetic:['Low water absorption supports faster drying.','Use gentle washing and low heat. Brush compacted pile lightly after drying.'],
 denim:['Dense cotton twill absorbs water and dries slowly at seams.','Wash dark pieces separately, inside out. Air-dry away from direct sun.']
 };
 const levels=['','Low','Modest','Medium','Good','High'];
 const list=rows.map(row=>{
   const [name,season,weave,gsm,ratings,fibre,cost,garments,texture,advantage,limitation,identify]=row.split('|');
   const [air,warmth,dry,recovery,wear]=[...ratings].map(Number);
   return {name,season,weave,gsm,fibre,cost,garments,texture,advantage,limitation,identify,air,warmth,dry,recovery,wear,moisture:care[fibre][0],care:care[fibre][1],comfort:advantage+'. '+limitation+'.'};
 });
 return {list,byName:Object.fromEntries(list.map(f=>[f.name,f])),levels};
})();
