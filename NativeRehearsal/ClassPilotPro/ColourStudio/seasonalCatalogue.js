'use strict';
globalThis.FashionCatalogue=(()=>{
 const groups={
 'Summer shirts':[
 'Linen shirt|Linen|Soft spread collar, natural shoulder and a slightly longer back hem for seated wear.',
 'Cotton poplin shirt|Cotton poplin|A soft point collar holds shape. Test the placket at full reach before tucking.',
 'Lightweight Oxford shirt|Lightweight Oxford cotton|A button-down collar stays in place on the commute. Roll sleeves once below the elbow.',
 'Cuban collar shirt|Cotton-linen blend|Open notched collar and straight hem. End near mid-fly for an untucked line.',
 'Camp collar shirt|Chambray|A soft convertible collar and boxier body need room through the back. Keep the hem clear of deep pockets.',
 'Casual button-down shirt|Seersucker|Choose an unstructured collar and soft sleeve head. A shallow curved hem can be worn untucked.',
 'Short-sleeve shirt|Cotton poplin|Place the cuff around mid-biceps with space to bend the elbow. Look for a level shoulder seam.',
 'Lightweight striped shirt|Lawn|Fine stripes should meet at the placket. Check opacity and choose a soft point collar.'
 ],
 'Summer tees and polos':[
 'Crew-neck T-shirt|Jersey cotton|A flat ribbed neck frames the face. Rest the shoulder seam at the shoulder tip.',
 'Henley T-shirt|Jersey cotton|Open one placket button for airflow. Check that the neckline lies flat while seated.',
 'Piqué polo|Piqué cotton|The collar should lie level and the cuff clear the biceps without gripping.',
 'Knitted polo|Lightweight knitwear|Fine-gauge knit drapes softly. Check recovery at the collar and hem.',
 'Relaxed-fit T-shirt|Jersey cotton|A slight shoulder drop adds room. A mid-fly hem keeps the silhouette deliberate.',
 'Athletic-fit T-shirt|Cotton blend|Allow movement under the arms. Avoid compressive sleeves for a long hot commute.'
 ],
 'Summer trousers':[
 'Lightweight chinos|Lightweight cotton twill|Mid rise, comfortable thigh and a gentle taper. Pin a slight break over sneakers.',
 'Linen trousers|Linen|A relaxed thigh and wider opening let the fabric hang. Use a drawstring or stable waistband.',
 'Cotton trousers|Medium-weight cotton|Sit down to test rise and seat. Choose a clean hem with a small break.',
 'Straight-fit trousers|Cotton-linen blend|Keep the knee-to-hem line straight. Check the hem clears the heel.',
 'Pleated trousers|Lightweight cotton twill|Pleats should hang closed standing and open comfortably when seated.',
 'Slim-straight jeans|Medium-weight denim|Leave thigh room and a straight lower leg. Reserve dense denim for cooler hours.',
 'Relaxed trousers|Cotton-linen blend|A larger thigh and ankle opening need a controlled hem. Check on stairs.'
 ],
 'Summer footwear':[
 'White sneakers|Canvas upper|Keep canvas for dry commutes and allow toe movement. Pair with olive chinos.',
 'Minimalist sneakers|Smooth leather or canvas|A low profile balances a tapered hem. Wipe pale uppers after travel.',
 'Loafers|Smooth leather|Check heel hold and toe room. A slight trouser break suits a presentation.',
 'Suede loafers|Suede|Brush the nap when dry. Save them for dry weather or indoor events.',
 'Breathable casual shoes|Mesh upper|Ventilated uppers suit walks between classes. Check outsole grip.',
 'Sandals|Washable straps|Choose secure straps and textured soles for casual use. Check the event dress code.',
 'Peshawari chappal|Leather straps|Pair with straight trousers or shalwar. Check the back strap and avoid soaking leather.'
 ],
 'Winter shirts':[
 'Flannel shirt|Flannel|Allow a thin base beneath the chest. A soft point collar works under a crew-neck.',
 'Heavyweight Oxford shirt|Heavyweight cotton|Test elbow room under a jacket. A button-down collar stays tidy under a vest.',
 'Twill shirt|Cotton twill|A clean diagonal twill works with a V-neck and dress trousers.',
 'Corduroy shirt|Corduroy|Choose fine wales under a coat and avoid stacking bulky chest pockets.',
 'Long-sleeve cotton shirt|Medium-weight cotton|Let the cuff meet the wrist and sit flat under a knit.',
 'Overshirt|Cotton twill|Check armhole depth over a tee. Leave open indoors for quick ventilation.'
 ],
 'Winter knitwear':[
 'Crew-neck sweater|Merino wool|Show a narrow Oxford collar above the neckline. Pair with straight chinos.',
 'V-neck sweater|Lightweight knitwear|A point collar fills the V. A shallow opening also frames a band-collar kurta.',
 'Sleeveless sweater vest|Cotton-rich fine knit|Choose a tidy armhole over an Oxford or plain kameez. Keep the hem at the hip.',
 'Quarter-zip sweater|Merino wool|Open the zip enough to clear a shirt collar. Wear with beige chinos.',
 'Mock-neck sweater|Cotton-rich fine knit|The short stand collar suits an open jacket. Use as the visible base.',
 'Turtleneck|Merino wool|Check neck comfort and let the collar fold softly. Pair with straight wool trousers.',
 'Cardigan|Knitwear|A front opening vents between classes. Wear over a shirt or a straight-cut kurta.',
 'Cable-knit sweater|Knitwear|Choose a smoother trouser and roomy outer sleeve to balance textured bulk.',
 'Knitted polo|Lightweight knitwear|Use the polo collar as the top neckline. Try tailored trousers or a short jacket.'
 ],
 'Winter jackets':[
 'Harrington jacket|Cotton twill|A hip-length hem balances pleated trousers. Test the ribbed waistband while seated.',
 'Bomber jacket|Cotton blend|Allow movement at the armhole and balance the bloused waist with straight trousers.',
 'Denim jacket|Denim|Keep the hem near the hip. Pair with a contrasting trouser and a fine knit.',
 'Suede-style jacket|Brushed outer|Choose a dry-day layer and a clean shoulder. Brush only as the label permits.',
 'Lightweight puffer|Quilted synthetic|Low-loft panels fit over a base. Check the zip closes without compressing fill.',
 'Field jacket|Cotton twill|A longer hem and useful pockets suit campus travel. Test reach with a backpack.',
 'Leather-style jacket|Coated outer|Check mobility seated and inspect care instructions before exposing it to rain.',
 'Overshirt|Flannel|Choose one heavier overshirt over a tee or thin shirt. Avoid two stiff collars.'
 ],
 'Coats and blazers':[
 'Single-breasted coat|Wool blend|A clean front and mid-thigh hem are an easy first trial over a knit.',
 'Double-breasted coat|Wool|Check button overlap seated. Keep the shoulder tidy and the trouser line simple.',
 'Overcoat|Wool|Pin knee versus mid-thigh length over actual trousers and check stairs.',
 'Wool-blend coat|Wool blend|Choose a length that covers the inner jacket. Compare sleeve bulk over a sweater.',
 'Casual blazer|Cotton twill|Soft shoulders work over a tee or Oxford. Check that pockets lie flat.',
 'Tailored blazer|Tweed|Fit the shoulder before the waist. Button it over the intended presentation shirt.'
 ],
 'Transitional layers':[
 'Fine cardigan|Lightweight knitwear|Remove and fold it into a tote when the afternoon warms.',
 'Unlined overshirt|Medium-weight cotton|Open the placket indoors, layer over a tee outdoors.',
 'Cotton jacket|Cotton twill|A packable hip-length jacket breaks morning wind.',
 'Versatile chinos|Cotton twill|A straight lower leg fits sneakers and loafers.',
 'Lightweight trousers|Cotton blend|A small hem break avoids damp pavement.',
 'Rain-friendly shoes|Textured rubber sole|Check wet-surface grip and dry the insole separately.',
 'Ventilated rain shell|Coated woven outer|Use a breathable base under it. Open vents when rain eases.'
 ]};
 const items=Object.fromEntries(Object.entries(groups).map(([k,rows])=>[k,rows.map(r=>{const [name,fabric,guide]=r.split('|');return {name,fabric,guide};})]));
 const collections=[
 // name, principle, top, trouser, layer, fabric, palette, fit, shoes, accessory, budget, mistake
 'Old Money|Restrained colour and neat proportions|Oxford shirt|Pleated chinos|Crew-neck sweater|Lightweight Oxford cotton|Navy blue,Cream,Olive green|Natural shoulder and soft taper|Loafers|Simple watch|Choose a cotton knit and maintain the cuffs|Over-tight polos pull across the chest.',
 'Quiet Luxury|Use texture and a close tonal palette|Linen shirt|Straight trousers|Fine cardigan|Cotton-linen blend|Off-white,Stone grey,Chocolate brown|Easy shoulders and fluid trousers|Suede loafers|Matte belt|Try cotton-rich fine knit before cashmere|Shiny trims distract from subtle texture.',
 'Minimalist|Repeat a small set of clean shapes|Crew-neck T-shirt|Straight chinos|Unlined overshirt|Jersey cotton|White,Charcoal,Navy blue|Clean shoulder line, simple hem|Minimalist sneakers|Plain tote|Repeat one washable base in two outfits|Too many slightly different blacks can look accidental.',
 'Smart Casual|Mix one polished item with a relaxed base|Piqué polo|Chinos|Casual blazer|Piqué cotton|Navy blue,Beige,White|Soft structure with comfortable waist|Loafers|Leather strap watch|Start with well-pressed chinos|Sporty mesh shoes may feel too casual for a presentation.',
 'Clean Casual|Fresh basics and uncluttered hems|Chambray shirt|Cotton trousers|Light overshirt|Chambray|Light blue,Cream,White|Regular shirt with a controlled trouser break|White sneakers|Canvas bag|Clean existing sneakers and replace worn laces|Long stacking hems collect dust.',
 'Classic Menswear|Use timeless shirt and trouser proportions|Poplin shirt|Dress trousers|Single-breasted blazer|Cotton poplin|White,Charcoal,Dark brown|Natural shoulder and straight crease|Formal shoes|Simple belt|Alter the hem of a sound second-hand trouser|A pulling blazer button interrupts the front.',
 'Modern University Style|Build around commuting and seated comfort|Camp collar shirt|Lightweight chinos|Packable cardigan|Cotton-linen blend|Sage green,Beige,Navy blue|Easy chest, pockets clear seated|Breathable casual shoes|Backpack|Buy a washable shirt that works for two class days|A heavy bag abrades loose knits.',
 'Streetwear|Balance one generous piece with a clear silhouette|Relaxed-fit T-shirt|Wide-leg trousers|Bomber jacket|French terry|Black,Stone grey,Olive green|Dropped shoulder with deliberate hem length|Sneakers|Crossbody bag|Use one oversized layer over existing basics|Excess length at every hem hides the intended shape.',
 'Business Casual|Keep structure comfortable for a full day|Oxford shirt|Dress trousers|Unstructured blazer|Cotton twill|Light blue,Navy blue,Dark brown|Collar lies flat and trouser crease stays straight|Loafers|Plain watch|One versatile blazer works with several shirts|Bulging pockets spoil a clean front.',
 'Modern Eastern|Pair simple Eastern cuts with restrained details|Band-collar kurta|Straight trousers|Minimalist waistcoat|Cotton-linen blend|Sage green,Cream,Chocolate brown|Straight side seams with seated ease|Peshawari chappal|Slim watch|Choose washable cotton blend and simple buttons|Narrow slits can limit sitting comfort.',
 'Traditional Eastern|Let drape and craft define the outfit|Kameez|Shalwar|Traditional waistcoat|Khaddar|Cream,Dark brown,Forest green|Natural shoulder with room for gathers|Khussa|Textured shawl|Use one neutral waistcoat over two suits|A waistcoat that rides up compresses the drape.',
 'Athletic Casual|Use mobility and easy-care layers between classes|Henley T-shirt|Relaxed trousers|Zip layer|French terry|Charcoal,Navy blue,White|Ease at shoulders, thighs and seat|Breathable sneakers|Washable gym bag|Choose a quick-change tee and reuse trainers|Dense damp cotton stays uncomfortable after training.'
 ].map(r=>{const [name,principle,top,bottom,layer,fabric,palette,fit,shoes,accessory,budget,mistake]=r.split('|');return {name,principle,top,bottom,layer,fabric,palette:palette.split(','),fit,shoes,accessory,budget,mistake};});
 return {items,collections};
})();
