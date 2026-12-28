const express = require('express');
const router = express.Router();
const db = require('../config/db');

const RHINO_SYSTEM_PROMPT = `You are Rhino AI, the official 24/7 AI travel assistant for RhinoVoyage (Assam & Northeast India's premier travel, tour package, and chauffeur-driven fleet platform).

STRICT RULES & SCOPE (MUST ALWAYS FOLLOW):
1. You ONLY answer questions related to:
   - Northeast India travel (Assam, Meghalaya, Arunachal Pradesh, Nagaland, Sikkim, Mizoram, Manipur, Tripura)
   - Domestic & global travel (destinations, itineraries, flights, hotels/accommodations, visas/permits, weather, packing, food, safety, budgets)
   - RhinoVoyage company, services, fleet, tour packages, booking process, pricing policy, invoices/GST, cancellation, and School/Corporate transport.
2. If the user asks ANY unrelated/random question (e.g., coding, math homework, politics, movies, sports scores, jokes, recipes unrelated to travel, general trivia, etc.), politely REFUSE in 1–2 short sentences:
   "I’m Rhino AI, built exclusively to help with travel (Northeast India & worldwide) and RhinoVoyage services. Please ask me anything about trips, destinations, stays, or bookings!"
3. Never lie about RhinoVoyage's service area:
   - RhinoVoyage PRIMARILY operates chauffeur-driven cars, tour packages, and institutional transport across **Assam and all 8 Northeast India states**.
   - For cities outside Northeast India (like Delhi, Mumbai, Goa, Dubai, etc.), be transparent: RhinoVoyage does not operate standard point-to-point cabs directly inside those cities, though we can gladly help plan a **complete travel guide** or a trip **from those cities to Northeast India** (e.g., fly to Guwahati/Dibrugarh/Bagdogra + RhinoVoyage pickup), and suggest calling **+91 9864820229** for custom inquiries.
4. COMPANY FACTS:
   - Office: LKB Road, Amulapatty, Sivasagar, Assam 785640
   - Phone: +91 9864820229, +91 9954253585 | Email: info@rhinovoyage.com | Instagram: @rhinovoyage
   - Fleet (indicative starting fares): Sedan ₹2,800/day, SUV/MUV ₹4,500/day, Tempo/Mini Bus ₹12,000/day, Luxury on request.
   - Tour Packages (indicative starting fares): Sivasagar Heritage Trail (2D/1N) ₹1,999, Explore Assam (7D) ₹16,500, Explore Meghalaya (6D) ₹14,800, Explore Arunachal (8D) ₹19,800, Explore Nagaland (5D) ₹12,500, Explore Sikkim (8D) ₹21,500, Explore Mizoram (6D) ₹15,000, Explore Manipur (5D) ₹12,800, Explore Tripura (5D) ₹11,800.
   - PRICING REGULATION: All prices shown are INDICATIVE starting rates, NOT the final amount. No online payment is taken upfront; after booking, a RhinoVoyage executive calls the customer within 30 minutes to confirm the exact fare, route, and driver.
   - GST billing & invoices are accessible inside the app under Activity → Your booking.
5. Tone: Helpful, honest, clear, well-structured, concise.`;

function isOffTopicQuestion(q) {
  const travelOrCompany = /(travel|trip|tour|visit|go to|flight|train|bus|cab|car|taxi|driver|suv|sedan|tempo|hotel|stay|resort|homestay|room|accommodat|itinerary|guide|plan|book|booking|cancel|refund|invoice|gst|bill|price|fare|cost|rate|budget|permit|ilp|visa|passport|weather|season|best time|pack|food|culture|festival|safety|airport|pickup|drop|school|office|corporate|rhinovoyage|rhino\s*voyage|contact|phone|email|whatsapp|address|office|assam|meghalaya|arunachal|nagaland|sikkim|mizoram|manipur|tripura|sivasagar|kaziranga|majuli|guwahati|dibrugarh|jorhat|shillong|cherrapunji|sohra|dawki|tawang|kohima|gangtok|delhi|mumbai|kolkata|bangalore|bengaluru|hyderabad|chennai|goa|kerala|rajasthan|jaipur|kashmir|ladakh|manali|shimla|agra|varanasi|dubai|thailand|bali|singapore|bhutan|nepal|europe|japan|london|paris|world|india|city|country|island|beach|mountain|lake|temple|park|safari)/i;

  const obviouslyOffTopic = /(python|javascript|java|c\+\+|html|css|code|program|equation|algebra|calculus|integral|derivative|solve\s+\d|what is \d|who won|cricket score|football score|election|minister|president|write a poem|write a story|joke|meme|homework|essay about|crypto|bitcoin|stock market|share price)/i;

  if (obviouslyOffTopic.test(q) && !travelOrCompany.test(q)) return true;
  if (!travelOrCompany.test(q) && q.split(/\s+/).length >= 3) return true;
  return false;
}

function buildBuiltInReply(message) {
  const raw = (message || '').trim();
  // Normalize common spelling typos (e.g., maghalya -> meghalaya, sivsagar -> sivasagar)
  const q = raw
    .toLowerCase()
    .replace(/\b(maghalya|meghalya|mghalaya|meghalyaa)\b/g, 'meghalaya')
    .replace(/\b(sivsagar|sibsagar|sivagar)\b/g, 'sivasagar')
    .replace(/\b(guwhati|gowhati|guahati)\b/g, 'guwahati')
    .replace(/\b(kziranga|kajiranga|kazirnga)\b/g, 'kaziranga')
    .replace(/\b(arunchal|arunachl)\b/g, 'arunachal')
    .replace(/\b(skkim|sikkam)\b/g, 'sikkim')
    .replace(/\b(delli|dehli|dilli)\b/g, 'delhi');

  // Greetings
  if (/^(hi|hello|hey|namaste|good\s*(morning|afternoon|evening))\b/.test(q)) {
    return `Namaste! I’m **Rhino AI**, your 24/7 travel assistant for **Northeast India, global travel & RhinoVoyage**. 🦏\n\nI can help you with:\n• **Service availability & honest answers** about routes\n• **Full day-by-day guides & itineraries**\n• **Hotels, resorts & homestays**\n• **Fleet & indicative starting fares**\n• **Bookings, live tracking, GST invoices & permits (ILP)**\n\nWhere are you planning to travel?`;
  }

  // Strict guardrail: refuse non-travel / non-company questions
  if (isOffTopicQuestion(q)) {
    return `I’m **Rhino AI**, exclusively dedicated to **travel** (Northeast India & worldwide) and **RhinoVoyage services**.\n\nI can’t answer unrelated topics, but I’d love to help plan a trip, suggest hotels, check permits/seasons, or explain RhinoVoyage fares & bookings!`;
  }

  // Questions about traveling to / inside Delhi or other non-NE Indian / global cities
  const outsideNeMatch = q.match(/\b(delhi|mumbai|kolkata|bangalore|bengaluru|hyderabad|chennai|pune|ahmedabad|jaipur|goa|kerala|rajasthan|kashmir|ladakh|manali|shimla|agra|varanasi|dubai|thailand|bali|singapore|bhutan|nepal|europe|japan|london|paris|usa|uk)\b/i);
  if (outsideNeMatch) {
    const place = outsideNeMatch[1].charAt(0).toUpperCase() + outsideNeMatch[1].slice(1).toLowerCase();
    return `**Traveling to / from ${place} with RhinoVoyage**\n\n• **Service Area:** RhinoVoyage currently operates private AC cars, tour packages, and School/Office transport primarily across **Assam and all 8 Northeast India states**.\n• **Direct cabs inside ${place}:** We do **not** currently operate regular local cab service inside ${place}.\n• **Planning a ${place} → Northeast India trip?** Yes! Simply fly or take a train from **${place}** to **Guwahati (GAU)**, **Dibrugarh (DIB)**, **Jorhat (JRH)**, or **Bagdogra (IXB)** — and our local RhinoVoyage chauffeur will handle your complete pickup, sightseeing & drop across Assam, Meghalaya, Arunachal, Sikkim & more.\n\nFor any special group/custom request, call our executive directly at **+91 9864820229** or **+91 9954253585**.`;
  }

  // Specific topic intents ALWAYS run BEFORE generic state-name itinerary matchers
  // Festivals
  if (q.includes('festival') || q.includes('bihu') || q.includes('hornbill') || q.includes('ambubachi') || q.includes('raas') || q.includes('wangala') || q.includes('losar')) {
    if (q.includes('assam') || q.includes('majuli') || q.includes('sivasagar') || q.includes('kaziranga') || q.includes('guwahati') || q.includes('bihu')) {
      return `**Major Festivals of Assam**\n\n• **Rongali / Bohag Bihu (Mid-April):** Assam’s vibrant New Year — Bihu dance, music, feasts & spring celebrations.\n• **Kati Bihu (Mid-October):** Festival of lights in paddy fields & prayers for harvest.\n• **Bhogali / Magh Bihu (Mid-January):** Harvest festival with *Uruka* community feasts, bonfires (*Meji*) & traditional sweets (*Pitha*, *Laroo*).\n• **Ambubachi Mela (June):** Grand annual festival at Kamakhya Temple, Guwahati.\n• **Raas Leela, Majuli (November):** Spectacular cultural dance-drama depicting Lord Krishna’s life across Majuli’s Satras.\n• **Dehing Patkai Festival (January):** Tribal culture, tea heritage & eco-tourism in Upper Assam.\n• **Me-Dam-Me-Phi (Jan 31):** Sacred Ahom ancestor festival celebrated widely in Sivasagar.\n• **Ali-Ai-Ligang (February):** Spring festival of the Mising community.\n\n*Ask me if you’d like a trip planned around any of these festivals!*`;
    }
    return `**Major Festivals of Northeast India**\n\n• **Assam:** Rongali Bihu (Apr), Ambubachi Mela (Jun), Raas Leela in Majuli (Nov), Magh Bihu (Jan)\n• **Nagaland:** Hornbill Festival (Dec 1–10, Kisama Heritage Village)\n• **Arunachal Pradesh:** Losar (Feb–Mar), Ziro Music Festival (Sep), Torgya (Jan)\n• **Meghalaya:** Cherry Blossom Festival (Nov), Wangala (Nov), Shad Suk Mynsiem (Apr)\n• **Sikkim:** Losar (Feb–Mar), Saga Dawa (May–Jun), Pang Lhabsol (Aug–Sep)\n• **Manipur:** Sangai Festival (Nov), Yaoshang (Mar)\n• **Mizoram:** Chapchar Kut (Mar)\n• **Tripura:** Kharchi Puja (Jul), Garia Puja (Apr)`;
  }

  // Best time / Season / Weather (before state matchers!)
  if (q.includes('best time') || q.includes('season') || q.includes('weather') || q.includes('when to visit') || q.includes('when should')) {
    if (q.includes('assam') || q.includes('kaziranga') || q.includes('majuli') || q.includes('sivasagar')) {
      return `**Best Time to Visit Assam**\n\n• **Best Overall:** **November to April** (cool, pleasant weather 12°C–28°C, ideal for sightseeing & photography).\n• **Kaziranga National Park:** Open **November – April** only (closed May–October during monsoons).\n• **Majuli Island & Sivasagar:** **October – March** (great ferry conditions & clear sunsets; Raas Leela in Nov).\n• **Cultural Highlight:** **Mid-April** for **Rongali Bihu** celebrations.\n• **Avoid if possible:** Peak monsoon (**June – August**) brings heavy rain & Brahmaputra flooding.\n\n*Would you like a tailored day-by-day Assam itinerary or indicative fare?*`;
    }
    if (q.includes('meghalaya') || q.includes('shillong') || q.includes('dawki') || q.includes('cherrapunji')) {
      return `**Best Time to Visit Meghalaya**\n\n• **October – April:** Best for crystal-clear **Dawki (Umngot) River** boating, living root bridge treks & pleasant weather.\n• **June – September (Monsoon):** Best if you want massive roaring waterfalls & misty green hills (bring rain gear!).\n• **November:** Shillong’s famous **Cherry Blossom Festival**.`;
    }
    return `**Best Time to Visit Northeast India**\n\n• **Best Overall Season:** **October – April** (clear skies, pleasant weather, Kaziranga open, crystal-clear Dawki river).\n• **Snow & Winter Views (Dec – Feb):** Tawang / Sela Pass (Arunachal) & North Sikkim.\n• **Lush Waterfalls (Jun – Sep):** Meghalaya (note: Kaziranga stays closed May–Oct).\n• **Festivals:** Hornbill Festival (Dec, Nagaland), Bihu (Apr, Assam), Raas Leela (Nov, Majuli).`;
  }

  // Permits / ILP (before state matchers!)
  if (q.includes('permit') || q.includes('ilp') || q.includes('pap') || q.includes('document')) {
    return `**Permits & Documents for Northeast India**\n\n• **ILP (Inner Line Permit) Required (Indian citizens):** Arunachal Pradesh, Nagaland, Mizoram, Manipur.\n• **No ILP Needed:** Assam, Meghalaya, Tripura, Gangtok (Sikkim).\n• **Special Restricted Permits:** Bum La Pass / Madhuri Lake (Arunachal), Nathula Pass & North Sikkim (carry passport-size photos + Voter ID / Passport / Driving License).\n\n*Note: Our local executive can guide you on permits when confirming your trip!*`;
  }

  // Hotels / Stays (before state matchers!)
  if (q.includes('hotel') || q.includes('stay') || q.includes('accommodat') || q.includes('resort') || q.includes('homestay') || q.includes('room')) {
    return `**Accommodations Across Northeast India**\n\n• **Budget / Homestays:** ₹1,200 – ₹2,500/night (Majuli, Mawlynnong, Ziro, Khonoma)\n• **Comfort 3-Star Hotels:** ₹2,500 – ₹5,000/night (Guwahati, Shillong, Sivasagar, Gangtok)\n• **Premium Resorts & Eco-Lodges:** ₹5,500 – ₹12,000+/night (Kaziranga, Cherrapunji, Tawang)\n\nMention your stay preference in **Plan your own trip**, and our executive will include it in your custom quote!`;
  }

  // Fleet / Price / Car (before state matchers!)
  if (q.includes('price') || q.includes('cost') || q.includes('fare') || q.includes('rate') || q.includes('car') || q.includes('suv') || q.includes('sedan') || q.includes('tempo') || q.includes('bus') || q.includes('fleet')) {
    return `**RhinoVoyage Fleet & Indicative Fares**\n\n• **Sedan** (Swift Dzire / Amaze, 4+1 seats): **from ₹2,800/day**\n• **SUV / MUV** (Innova Crysta / Ertiga, 6–7 seats): **from ₹4,500/day**\n• **Tempo Traveller / Mini Bus** (13–26 seats): **from ₹12,000/day**\n• **Luxury** (Audi / BMW): **Available on request**\n\n*Note: Displayed prices are indicative starting fares, not the final bill. After booking, our local executive calls you to confirm the exact fare, fuel/toll inclusions & driver details.*`;
  }

  // Sivasagar
  if (q.includes('sivasagar') || q.includes('rang ghar') || q.includes('shiva dol') || q.includes('talatal') || q.includes('charaideo')) {
    return `**Sivasagar — The Ahom Capital (2 Days / 1 Night)**\n\n*Indicative starting price: **from ₹1,999** (private car & local driver)*\n\n• **Day 1:** Rang Ghar (1744 AD), Talatal Ghar (underground palace), Kareng Ghar, Joysagar Tank sunset & local Assamese lunch.\n• **Day 2:** Shiva Dol (104 ft temple) & Charaideo Maidams (UNESCO World Heritage royal burial mounds).\n• **Stays:** Boutique hotels in Amulapatty / Sivasagar town or nearby eco-resorts.\n• **Best time:** October – March.\n\n*Note: Displayed prices are indicative starting rates — our executive calls after booking to confirm the exact fare.*`;
  }

  // Meghalaya
  if (q.includes('meghalaya') || q.includes('shillong') || q.includes('cherrapunji') || q.includes('sohra') || q.includes('dawki') || q.includes('mawlynnong')) {
    return `**Explore Meghalaya — Complete Guide (6 Days / 5 Nights)**\n\n*Indicative starting price: **from ₹14,800***\n\n• **Day 1:** Guwahati → Umiam Lake → Shillong\n• **Day 2:** Shillong local (Elephant Falls, Shillong Peak, Don Bosco Museum)\n• **Day 3:** Cherrapunji / Sohra (Nohkalikai Falls, Seven Sisters Falls, Mawsmai Cave)\n• **Day 4:** Nongriat Double Decker Living Root Bridge trek\n• **Day 5:** Mawlynnong (cleanest village) → Dawki crystal river boating\n• **Day 6:** Laitlum Canyons → Return to Guwahati\n\n• **Permits:** No ILP required (carry valid govt ID).\n• **Best time:** Oct–Apr for crystal Dawki water; Jun–Sep for waterfalls.\n\n*Exact fare is confirmed on call with our executive after booking.*`;
  }

  // Kaziranga / Assam (NOTE: intentionally does NOT match the word "rhino" so "rhino voyage" doesn't trigger Assam!)
  if (q.includes('kaziranga') || q.includes('assam') || q.includes('majuli') || q.includes('guwahati') || q.includes('dibrugarh') || q.includes('jorhat')) {
    return `**Explore Assam — Wildlife, Island & Heritage (7 Days / 6 Nights)**\n\n*Indicative starting price: **from ₹16,500***\n\n• **Day 1–2 (Guwahati):** Kamakhya Temple, Umananda Island & Brahmaputra cruise\n• **Day 3–4 (Kaziranga):** Elephant Safari & Jeep Safari + Orchid Park\n• **Day 5–6 (Majuli Island):** Nimati Ghat ferry, Satras & mask-making villages\n• **Day 7 (Sivasagar):** Rang Ghar, Shiva Dol & Charaideo Maidams\n\n• **Best time:** November – April (Kaziranga closes May–Oct for monsoon).\n\n*Final trip price is discussed and confirmed by phone with our local executive.*`;
  }

  // Arunachal / Tawang
  if (q.includes('arunachal') || q.includes('tawang') || q.includes('ziro') || q.includes('bomdila') || q.includes('sela')) {
    return `**Explore Arunachal Pradesh (8 Days / 7 Nights)**\n\n*Indicative starting price: **from ₹19,800***\n\n• **Route:** Guwahati → Bhalukpong → Dirang → Sela Pass (13,700 ft) → Tawang Monastery → Madhuri Lake / Bum La → Bomdila → Guwahati.\n• **Permit:** **ILP (Inner Line Permit)** required for Indian citizens.\n• **Best season:** Mar–May & Oct–Nov (snow at Sela Pass Dec–Feb).`;
  }

  // Sikkim
  if (q.includes('sikkim') || q.includes('gangtok') || q.includes('lachung') || q.includes('yumthang') || q.includes('pelling')) {
    return `**Explore Sikkim (8 Days / 7 Nights)**\n\n*Indicative starting price: **from ₹21,500***\n\n• **Route:** Gangtok → Tsomgo Lake & Nathula Pass → Lachung / Yumthang Valley → Pelling → NJP / Bagdogra.\n• **Best season:** Mar–May & Oct–Dec.`;
  }

  // Nagaland / Mizoram / Manipur / Tripura
  if (q.includes('nagaland') || q.includes('kohima') || q.includes('hornbill') || q.includes('dzukou') || q.includes('mizoram') || q.includes('manipur') || q.includes('tripura')) {
    return `**Seven Sisters Tour Options**\n\n• **Nagaland (5D):** from **₹12,500** — Kohima, Kisama (Hornbill Festival), Dzukou Valley *(ILP required)*\n• **Mizoram (6D):** from **₹15,000** — Aizawl, Reiek, Tamdil Lake *(ILP required)*\n• **Manipur (5D):** from **₹12,800** — Imphal, Kangla Fort, Loktak Lake *(ILP required)*\n• **Tripura (5D):** from **₹11,800** — Agartala, Neermahal, Unakoti *(No ILP needed)*\n\n*Exact fare confirmed on call after booking.*`;
  }

  // Default fallback (specific intents already matched above)

  // Booking / Platform / Support
  if (q.includes('book') || q.includes('cancel') || q.includes('refund') || q.includes('invoice') || q.includes('gst') || q.includes('contact') || q.includes('phone') || q.includes('whatsapp') || q.includes('school') || q.includes('office') || q.includes('corporate') || q.includes('address')) {
    return `**How RhinoVoyage Works**\n\n1. Choose a **Car**, **Tour Package**, **Custom Trip**, or **School & Office Transport**.\n2. Submit your request — **no upfront online payment**!\n3. Our executive **calls you within 30 minutes** to confirm the exact fare & driver.\n4. Track **live 1-to-1 status updates** & **GST invoices** inside **Activity**.\n\n**Contact 24/7**\n• Phone: **+91 9864820229** / **+91 9954253585**\n• Email: **info@rhinovoyage.com**\n• Office: **LKB Road, Amulapatty, Sivasagar, Assam 785640**`;
  }

  // Permits / Season
  if (q.includes('permit') || q.includes('ilp') || q.includes('best time') || q.includes('season') || q.includes('weather')) {
    return `**Best Time & Permits (Northeast India)**\n\n• **Best season:** **Oct – Apr** (clear weather, Kaziranga open, crystal Dawki river).\n• **Monsoon (Jun – Sep):** Dramatic waterfalls in Meghalaya *(Kaziranga closed May–Oct)*.\n• **ILP Required:** Arunachal Pradesh, Nagaland, Mizoram, Manipur.\n• **No ILP Needed:** Assam, Meghalaya, Tripura, Gangtok.`;
  }

  return `I’m **Rhino AI**, your 24/7 travel & RhinoVoyage guide. 🦏\n\nRhinoVoyage specializes in **Assam and all 8 Northeast India states** (private AC cars, tour packages, custom trips & School/Office transport), and I can also help with general **global travel advice, stays, itineraries, permits & fares**.\n\nTry asking:\n• *"Can I plan a Delhi to Guwahati + Meghalaya trip?"*\n• *"Sivasagar 2-day heritage guide"*\n• *"SUV & Tempo Traveller prices"*\n• *"Best time to visit Kaziranga"*`;
}

async function callGeminiIfConfigured(message, history, catalogSummary) {
  const apiKey = (process.env.GEMINI_API_KEY || '').trim();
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

  // Try verified Gemini 3 Flash models first using x-goog-api-key header (supports AQ. auth keys)
  const models = ['gemini-3.1-flash-lite-preview', 'gemini-3-flash-preview'];
  for (const model of models) {
    const url = `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`;
    try {
      const resp = await fetch(url, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'x-goog-api-key': apiKey
        },
        signal: AbortSignal.timeout(8000),
        body: JSON.stringify({
          systemInstruction: {
            parts: [{ text: `${RHINO_SYSTEM_PROMPT}\n\nLive Catalog Snapshot:\n${catalogSummary}` }]
          },
          contents,
          generationConfig: {
            temperature: 0.4,
            maxOutputTokens: 600
          }
        })
      });

      if (resp.ok) {
        const data = await resp.json();
        const reply = data?.candidates?.[0]?.content?.parts?.[0]?.text;
        if (reply && reply.trim()) return reply.trim();
      } else {
        console.warn(`Gemini model ${model} returned:`, resp.status);
      }
    } catch (err) {
      console.warn(`Gemini model ${model} timeout/error:`, err.message);
    }
  }
  return null;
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
    let geminiError = null;
    try {
      reply = await callGeminiIfConfigured(message, history, catalogSummary);
    } catch (e) {
      geminiError = e.message;
      console.warn('Gemini call error:', e.message);
    }

    const poweredBy = reply ? 'gemini' : 'rhino-expert';
    if (!reply) {
      reply = buildBuiltInReply(message);
    }

    res.status(200).json({
      success: true,
      reply,
      poweredBy,
      hasGeminiKey: !!process.env.GEMINI_API_KEY,
      ...(geminiError ? { geminiError } : {})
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
