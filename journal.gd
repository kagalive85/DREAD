extends RefCounted
const PAGES=[
["01    /    Death certificate","At 03:11, Sergeant Rowan died in the recovery ward. Dr. Vale continued compressions until both her wrists fractured.\n\nAt 03:22 a pulse appeared on the monitor. A second pulse followed, eleven seconds behind the first. Both traces are still running. The second monitor is attached to an empty bed."],
["02    /    A bell without a tongue","Order 731 authorized the recovery of personal effects from eleven soldiers. Eleven breastplates came down the conveyor. The furnace produced twelve bells.\n\nWe weighed them twice. The last bell has the exact mass of the surgeon who went missing on Tuesday."],
["03    /    Audition","The choir sings the names of the dead back into their lungs. That was the theory. Then we heard a living voice in the choir, begging us to stop.\n\nIt was mine. I had been here before.\n\nELIAN VALE    /    Last entry"],
["04    /    The sacristan","I keep the chapel because nobody else remembers where it was. Each time you visit I leave another candle at the foot of your bed.\n\nThere are eleven thousand candles, Rowan. You have never asked me to blow them out."],
["I    /    Blood witness","A man climbed out of the empty bed. Same face, same scars, no shadow. I asked him the name of his mother. He said, ‘I remember loving her. Is that enough?’\n\nWe transferred him to the foundry. There was nowhere else to put a memory."],
["II    /    Counterweight","The devil cannot take a breath without permission. So he lends out his own. For every borrowed breath, a bell must ring below.\n\nA dead soldier may recall that breath by breaking the crown. The soldier must know whose lungs it fills."],
["III    /    The eleventh name","You are the breath. Rowan is the man inside the bell. Both of you remember the rain on the day he enlisted. Both of you are real.\n\nCollect all three witnesses. Break the crown with less than 70 corruption and there may be room for two in that bed."]]
const VO={
"vale0":["DR. VALE","Can you hear me? It’s Doctor Vale. You were dead for eleven minutes."],
"vale1":["DR. VALE","Every bell on Earth is ringing. They started when your heart did."],
"vale2":["DR. VALE","The walls are thin here. Look through the Veil. Find the red seal."],
"vale3":["DR. VALE","The foundry made a bell for every soldier we lost. I signed the order."],
"vale4":["DR. VALE","We got your body back. Your soul is still down there. I’m so sorry."],
"lucifer0":["UNKNOWN","Eleven minutes. Is that what she told you?"],
"lucifer1":["UNKNOWN","Down here, you spent eleven years begging me to let you die."],
"lucifer2":["THE DEVIL","Do you recognise this sound? I cast that bell from your armour."],
"lucifer3":["THE DEVIL","I let something wear your skin. And now it thinks it has a soul."],
"lucifer4":["THE DEVIL","Go on. Take my crown. You know exactly what it costs."]}
const ENDINGS=[
["A quiet Earth","You break the crown. The bells fall silent, one city at a time. Vale stays beside the empty bed until sunrise.\n\nYou give Rowan your last breath. He opens his eyes and asks why he remembers dying twice."],
["The inheritance","You fit the crown over your temples. It is warm. Somewhere above, a surgeon begins compressions.\n\nFor the first time you hear a prayer addressed to you. You wait eleven minutes before answering."],
["Room for two","You name the witness, the counterweight, the man inside the bell. The crown cracks like ice.\n\nTwo monitors sound in the ward. Vale puts a hand on each of your wrists and starts to laugh. Outside, the rain smells just as you remember."],
["Black lung","The crown breaks. The corruption in your lungs holds its shape. Vale hears the ringing stop and kneels beside your bed.\n\nWhen you breathe out, every window on Earth turns black."]]
const MODS=[
["Ballistics","Research weak points. Headshots inflict triple damage.",4],
["Overpressure","Fit high-pressure chambers. All guns deal 30% more damage.",6],
["Reliquary","Graft a saint’s rib. Raise maximum vitality by 40.",5],
["Hemophage","Splice infernal tissue. Each kill restores 6 vitality.",6],
["Capacitor","Double the rate of essence recovery.",5],
["Consecration","Halve corruption gained while inside the Veil.",4],
["Field dressing","Craft a dressing. Recover 55 vitality.",2],
["Absolution","Distil ashes. Remove 25 corruption.",4]]
const GUNS=["VIGIL  /  11 MM","VESPER  /  8 GA","ARC  /  MK III","THE MAW"]
const TIPS=["LMB   Fire     •     RMB   Focus     •     R   Reload     •     Space   Riftstep","1 – 2   Switch weapons     •     Q   Reflex     •     F   Reave a wounded target","3   Arc repeater     •     C   Possess a demon     •     F   Reave","4   The Maw     •     X   Judgement     •     Use cover against volleys"]
