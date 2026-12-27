const express = require('express');
const router = express.Router();
const db = require('../config/db');

const RHINO_SYSTEM_PROMPT = `You are Rhino AI, the official 24/7 travel assistant for RhinoVoyage (Assam & Northeast India's premier travel, tour package, and chauffeur-driven fleet platform).

Always follow these facts accurately:
- Company: RhinoVoyage, LKB Road, Amulapatty, Sivasagar, Assam 785640.
- Contact: +91 9864820229, +91 9954253585, Email: info@rhinovoyage.com, Instagram: @rhinovoyage.
- Core Services: Private AC car rentals with verified local drivers, curated tour packages across all 8 Northeast states, custom itineraries, airport transfers, and School & Corporate transport contracts.
- Fleet (indicative starting fares):
  • Sedan (Swift Dzire / Amaze or similar, 4+1 seats): from ₹2,800/day
  • SUV / MUV (Innova Crysta / Ertiga or similar, 6–7 seats): from ₹4,500/day
  • Tempo Traveller / Mini Bus (13–26 seats): from ₹12,000/day
  • Luxury (Audi / BMW): on request / subject to availability
- Tour Packages (indicative starting prices):
  • Sivasagar Heritage Trail (2D/1N): from ₹1,999
  • Explore Assam (7D/6N): from ₹16,500
  • Explore Meghalaya (6D/5N): from ₹14,800
  • Explore Arunachal (8D/7N): from ₹19,800
  • Explore Nagaland (5D/4N): from ₹12,500
  • Explore Sikkim (8D/7N): from ₹21,500
  • Explore Mizoram (6D/5N): from ₹15,000
  • Explore Manipur (5D/4N): from ₹12,800
  • Explore Tripura (5D/4N): from ₹11,800
- Important Pricing Rule: ALL shown prices are indicative starting amounts, NOT the final fare. After the user submits a booking request, a RhinoVoyage executive calls them to discuss requirements and confirm the exact price over the phone.
- Fuel, tolls & parking are typically included in confirmed quotes. GST billing & invoices are available in the app under Activity / Your Booking.
- Help users with: full day-by-day travel guides, accommodations/homestays/hotels recommendations, Inner Line Permits (ILP for Arunachal, Nagaland, Mizoram, Manipur), best seasons, packing, safety, local food, transport timing, and any doubts about the RhinoVoyage app or website.
- Tone: warm, concise, expert, structured with clean bullet points and headings. Never invent fake booking IDs or claim to have charged a card.`;

function buildBuiltInReply(message) {
  const q = (message || '').toLowerCase();

  // Greetings
  if (/^(hi|hello|hey|namaste|good\s*(morning|afternoon|evening))\b/.test(q.trim())) {
    return `Namaste! I'm **Rhino AI**, your 24/7 Northeast India travel & RhinoVoyage guide. 🦏\n\nI can help you with:\n• **Full day-by-day itineraries** (Assam, Meghalaya, Arunachal, Sikkim, Nagaland, Mizoram, Manipur, Tripura)\n• **Indicative prices & fleet options** (Sedan, SUV, Tempo Traveller)\n• **Hotels, stays & homestay suggestions**\n• **Permits (ILP), best season, food & safety tips**\n• **How RhinoVoyage booking, GST invoices & support work**\n\nWhere would you like to travel?`;
  }

  // Sivasagar
  if (q.includes('sivasagar') || q.includes('rang ghar') || q.includes('shiva dol') || q.includes('talatal') || q.includes('charaideo')) {
    return `**Sivasagar — The Ahom Capital (2 Days / 1 Night)**\n\n*Indicative starting price: **from ₹1,999** (private car & local driver)*\n\n**Day 1 – Royal Palaces & Tanks**\n• 09:00 AM: **Rang Ghar** (Asia's oldest surviving amphitheatre, 1744 AD)\n• 11:00 AM: **Talatal Ghar** (7-storey palace with secret underground tunnels)\n• 01:00 PM: Traditional Assamese lunch (Try *Masor Tenga* & *Duck curry*)\n• 03:00 PM: **Kareng Ghar** (Gargaon royal palace)\n• 05:30 PM: Sunset walk at **Joysagar Tank**\n\n**Day 2 – Sacred Temples & UNESCO Maidams**\n• 08:30 AM: **Shiva Dol** (104 ft, tallest Shiva temple in India)\n• 10:30 AM: **Charaideo Maidams** (UNESCO World Heritage royal burial mounds)\n• 02:00 PM: Drop back at Sivasagar / Jorhat / Dibrugarh\n\n**Best stays:** Hotel Deo Koranga, Brahmaputra Jungle Resort (nearby), or boutique town hotels in Amulapatty.\n**Best season:** October – March.\n\n*Note: Displayed prices are indicative starting rates — our executive will call after booking to confirm the exact fare.*`;
  }

  // Meghalaya
  if (q.includes('meghalaya') || q.includes('shillong') || q.includes('cherrapunji') || q.includes('sohra') || q.includes('dawki') || q.includes('mawlynnong')) {
    return `**Explore Meghalaya — Complete Travel Guide (6 Days / 5 Nights)**\n\n*Indicative starting price: **from ₹14,800***\n\n• **Day 1:** Guwahati → Umiam Lake → Shillong (Police Bazaar)\n• **Day 2:** Shillong local (Elephant Falls, Shillong Peak, Don Bosco Museum, Ward's Lake)\n• **Day 3:** Shillong → Cherrapunji / Sohra (Nohkalikai Falls, Seven Sisters Falls, Mawsmai Cave)\n• **Day 4:** Nongriat Double Decker Living Root Bridge trek (start early!)\n• **Day 5:** Mawlynnong (Asia's cleanest village) → Dawki Umngot crystal river boating\n• **Day 6:** Laitlum Canyons sunrise → Return to Guwahati\n\n**Stays:**\n• *Shillong:* Police Bazaar / Laitumkhrah boutique hotels\n• *Cherrapunji:* Eco resorts & valley-view homestays\n• *Dawki / Shnongpdeng:* Riverside camps\n\n**Best season:** Oct–Apr for crystal-clear Dawki water; Jun–Sep for dramatic waterfalls.\n**Tip:** No ILP needed for Meghalaya (carry valid govt ID).\n\n*Exact fare is confirmed on call with our executive after you submit a booking request.*`;
  }

  // Kaziranga / Assam
  if (q.includes('kaziranga') || q.includes('assam') || q.includes('majuli') || q.includes('guwahati') || q.includes('rhino')) {
    return `**Explore Assam — Wildlife, River Island & Heritage (7 Days / 6 Nights)**\n\n*Indicative starting price: **from ₹16,500***\n\n• **Day 1–2 (Guwahati):** Kamakhya Temple, Umananda Island, Brahmaputra sunset cruise & Kalakshetra\n• **Day 3–4 (Kaziranga):** Early morning **Elephant Safari** (Central/Western range) + Afternoon **Jeep Safari** + Orchid Park cultural show\n• **Day 5–6 (Majuli Island):** Nimati Ghat ferry → Kamalabari & Auniati Satras, mask-making village, sunset by the Brahmaputra\n• **Day 7 (Sivasagar):** Rang Ghar, Shiva Dol & Charaideo Maidams\n\n**Best time:** **November – April** (Kaziranga is closed May–Oct due to monsoons).\n**Stays:** Eco-lodges/resorts in Kohora (Kaziranga), bamboo cottages in Majuli, city hotels in Guwahati.\n\n*Final trip fare is discussed and confirmed by phone with our local executive.*`;
  }

  // Arunachal / Tawang
  if (q.includes('arunachal') || q.includes('tawang') || q.includes('ziro') || q.includes('bomdila') || q.includes('sela')) {
    return `**Explore Arunachal Pradesh (8 Days / 7 Nights)**\n\n*Indicative starting price: **from ₹19,800***\n\n• **Day 1:** Guwahati → Bhalukpong → Dirang\n• **Day 2:** Dirang Monastery, hot water spring & Sangti Valley\n• **Day 3:** Cross **Sela Pass (13,700 ft)** → Jaswant Garh → Tawang\n• **Day 4:** **Tawang Monastery**, War Memorial & Giant Buddha\n• **Day 5:** Madhuri Lake (Shonga-tser) & Bum La Pass (permit required)\n• **Day 6–7:** Bomdila Monastery & scenic return\n• **Day 8:** Drop at Guwahati\n\n**Permit Required:** **ILP (Inner Line Permit)** for Indian citizens; **PAP** for foreign nationals (apply online or ask our executive to help!).\n**Best season:** March–May (flowers) & Oct–Nov (clear snow peaks). Winter (Dec–Feb) brings heavy snowfall at Sela Pass.\n**Recommended vehicle:** SUV / MUV (Innova Crysta / Ertiga) for mountain comfort.`;
  }

  // Sikkim
  if (q.includes('sikkim') || q.includes('gangtok') || q.includes('lachung') || q.includes('yumthang') || q.includes('pelling')) {
    return `**Explore Sikkim (8 Days / 7 Nights)**\n\n*Indicative starting price: **from ₹21,500***\n\n• **Day 1–2 (Gangtok):** MG Marg, Rumtek Monastery, Ropeway & Banjhakri Falls\n• **Day 3:** Tsomgo Lake, Baba Mandir & Nathula Pass (permit needed, closed Mon–Tue)\n• **Day 4–5 (Lachung / Yumthang):** Valley of Flowers & Zero Point snow views\n• **Day 6–7 (Pelling):** Skywalk, Rabdentse Ruins & Kanchenjunga sunrise\n• **Day 8:** Return to NJP / Bagdogra\n\n**Best season:** Mar–May & Oct–Dec. **Tip:** Carry passport-size photos + Voter ID/Passport/Driving License for North Sikkim permits.`;
  }

  // Nagaland / Mizoram / Manipur / Tripura
  if (q.includes('nagaland') || q.includes('kohima') || q.includes('hornbill') || q.includes('dzukou') || q.includes('mizoram') || q.includes('manipur') || q.includes('tripura')) {
    return `**Seven Sisters Tour Options**\n\n• **Explore Nagaland (5 Days):** from **₹12,500** — Kohima War Cemetery, Kisama Heritage Village (Hornbill Festival in Dec), Khonoma & Dzukou Valley. *(ILP required)*\n• **Explore Mizoram (6 Days):** from **₹15,000** — Aizawl, Durtlang Hills, Reiek Heritage Village & Tamdil Lake. *(ILP required)*\n• **Explore Manipur (5 Days):** from **₹12,800** — Imphal, Kangla Fort, Ima Keithel & Loktak Lake floating phumdis. *(ILP required)*\n• **Explore Tripura (5 Days):** from **₹11,800** — Agartala, Ujjayanta Palace, Neermahal Water Palace & Unakoti. *(No ILP needed)*\n\n*All fares are indicative starting amounts — our executive confirms the final price by phone after booking.*`;
  }

  // Fleet / Price / Car
  if (q.includes('price') || q.includes('cost') || q.includes('fare') || q.includes('rate') || q.includes('car') || q.includes('suv') || q.includes('sedan') || q.includes('tempo') || q.includes('bus') || q.includes('fleet')) {
    return `**RhinoVoyage Fleet & Indicative Prices**\n\n• **Sedan** (Swift Dzire / Amaze, 4+1 seats): **from ₹2,800/day**\n• **SUV / MUV** (Innova Crysta / Ertiga, 6–7 seats): **from ₹4,500/day**\n• **Tempo Traveller / Mini Bus** (13–26 seats): **from ₹12,000/day**\n• **Luxury** (Audi / BMW): **Available on special request**\n\n**Included:** Private AC vehicle, verified local driver, fuel, tolls & parking (confirmed on your quote).\n\n**Important Note:** Displayed amounts are **indicative starting rates**, not the final bill. After you submit a request in the app/website, our **local executive calls you** to discuss your exact route, dates & requirements and confirms the final price over the phone.`;
  }

  // Hotels / Accommodation
  if (q.includes('hotel') || q.includes('stay') || q.includes('accommodat') || q.includes('resort') || q.includes('homestay') || q.includes('room')) {
    return `**Accommodations & Stays Across Northeast India**\n\nWe help arrange or coordinate clean, verified stays matched to your budget:\n• **Budget / Homestays:** ₹1,200 – ₹2,500/night (authentic local hospitality & home-cooked food in Majuli, Mawlynnong, Ziro, Khonoma)\n• **Comfort 3-Star Hotels:** ₹2,500 – ₹5,000/night (Guwahati, Shillong, Sivasagar, Gangtok, Dibrugarh)\n• **Premium Resorts & Eco-Lodges:** ₹5,500 – ₹12,000+/night (Kaziranga wildlife lodges, Cherrapunji cliffside resorts, Tawang boutique stays)\n\nJust mention your preferred stay category in **Plan Your Own Trip** or **Special preferences**, and our executive will include it in your custom call quote!`;
  }

  // Booking / Invoice / Platform / Contact / School / Corporate
  if (q.includes('book') || q.includes('how') || q.includes('cancel') || q.includes('refund') || q.includes('invoice') || q.includes('gst') || q.includes('contact') || q.includes('phone') || q.includes('whatsapp') || q.includes('school') || q.includes('office') || q.includes('corporate')) {
    return `**How RhinoVoyage Works**\n\n1. Choose a **Car**, **Tour Package**, **Custom Trip**, or **School & Office Transport** in the app or website.\n2. Submit your request — **no upfront online payment required!**\n3. Receive an instant confirmation alert in your app & email.\n4. Our executive **calls you within 30 minutes** to finalize your route, driver, stay & exact price.\n5. Track live status, download **GST invoices**, and view trip history under **Activity**.\n\n**24/7 Support & Contact**\n• Phone: **+91 9864820229** / **+91 9954253585**\n• Email: **info@rhinovoyage.com**\n• Office: **LKB Road, Amulapatty, Sivasagar, Assam 785640**\n• Instagram: **@rhinovoyage**`;
  }

  // Permit / ILP / Best time / Weather
  if (q.includes('permit') || q.includes('ilp') || q.includes('best time') || q.includes('season') || q.includes('weather') || q.includes('month')) {
    return `**Best Time & Permits for Northeast India**\n\n• **Best Overall Season:** **October – April** (pleasant weather, clear mountain views, Kaziranga open, crystal-clear Dawki river).\n• **Monsoon (June – Sept):** Best for Meghalaya's massive waterfalls & lush greenery (note: Kaziranga safaris stay closed May–Oct).\n• **Winter Snow (Dec – Feb):** Best for Tawang, Sela Pass & North Sikkim snow.\n\n**Inner Line Permit (ILP) Required:** Arunachal Pradesh, Nagaland, Mizoram, Manipur.\n**No Permit Needed:** Assam, Meghalaya, Tripura, Gangtok (special permits needed only for Nathula/North Sikkim).`;
  }

  // Default smart helpful reply
  return `I'm **Rhino AI**, your Northeast India & RhinoVoyage travel expert! 🦏\n\nI can create a **complete day-by-day guide**, suggest **hotels & homestays**, explain **permits (ILP) & best seasons**, share **indicative car/package prices**, or answer any question about **booking, GST invoices, and School/Office transport**.\n\nTry asking me:\n• *"Plan a 5-day Meghalaya trip with stays"*\n• *"Sivasagar 2-day heritage guide"*\n• *"Car rental prices for SUV and Tempo"*\n• *"Best time to visit Kaziranga & Majuli"*\n• *"How do I book and get my invoice?"*\n\nOr call our local executive anytime at **+91 9864820229**.`;
}

async function callGeminiIfConfigured(message, history, catalogSummary) {
  const apiKey = process.env.GEMINI_API_KEY;
  if (!apiKey) return null;

  const contents = [];
  if (Array.isArray(history)) {
    for (const h of history.slice(-8)) {
      if (h && typeof h.text === 'string' && h.text.trim()) {
        contents.push({
          role: h.role === 'user' ? 'user' : 'model',
          parts: [{ text: h.text.trim() }]
        });
      }
    }
  }
  contents.push({
    role: 'user',
    parts: [{ text: message }]
  });

  const url = `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${encodeURIComponent(apiKey)}`;
  const resp = await fetch(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      systemInstruction: {
        parts: [{ text: `${RHINO_SYSTEM_PROMPT}\n\nLive Catalog Snapshot:\n${catalogSummary}` }]
      },
      contents,
      generationConfig: {
        temperature: 0.65,
        maxOutputTokens: 700
      }
    })
  });

  if (!resp.ok) return null;
  const data = await resp.json();
  const reply = data?.candidates?.[0]?.content?.parts?.[0]?.text;
  return reply ? reply.trim() : null;
}

// @desc    Chat with Rhino AI travel & platform assistant
// @route   POST /api/ai/chat
// @access  Public
router.post('/chat', async (req, res) => {
  try {
    const message = (req.body?.message || '').toString().trim();
    const history = Array.isArray(req.body?.history) ? req.body.history : [];

    if (!message) {
      return res.status(400).json({ success: false, message: 'Message is required.' });
    }

    let catalogSummary = '';
    try {
      const pkgs = await db.find('packages');
      if (Array.isArray(pkgs) && pkgs.length > 0) {
        catalogSummary = pkgs
          .slice(0, 12)
          .map(p => `- ${p.title} (${p.duration || ''}): from ${p.price || 'On Call'}`)
          .join('\n');
      }
    } catch (_) {}

    let reply = null;
    try {
      reply = await callGeminiIfConfigured(message, history, catalogSummary);
    } catch (_) {}

    const poweredBy = reply ? 'gemini' : 'rhino-expert';
    if (!reply) {
      reply = buildBuiltInReply(message);
    }

    res.status(200).json({
      success: true,
      reply,
      poweredBy
    });
  } catch (err) {
    console.error('Rhino AI error:', err);
    res.status(200).json({
      success: true,
      reply: buildBuiltInReply(req.body?.message || ''),
      poweredBy: 'rhino-expert'
    });
  }
});

module.exports = router;
