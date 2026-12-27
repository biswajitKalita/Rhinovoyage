(function () {
  if (document.getElementById('rhino-ai-launcher')) return;

  const API_URL = (typeof window.getRhinoApiUrl === 'function'
    ? window.getRhinoApiUrl()
    : (window.location.origin + '/api')) + '/ai/chat';

  const style = document.createElement('style');
  style.textContent = `
    #rhino-ai-launcher {
      position: fixed;
      right: 22px;
      bottom: 88px;
      z-index: 9998;
      display: inline-flex;
      align-items: center;
      gap: 8px;
      padding: 12px 18px;
      border-radius: 999px;
      border: 1px solid rgba(255,255,255,0.18);
      background: linear-gradient(135deg, #17402e 0%, #0a7a4b 100%);
      color: #fff;
      font: 600 14px/1 Inter, system-ui, -apple-system, sans-serif;
      cursor: pointer;
      box-shadow: 0 10px 28px rgba(10, 42, 28, 0.32);
      transition: transform .18s ease, box-shadow .18s ease;
    }
    #rhino-ai-launcher:hover {
      transform: translateY(-2px);
      box-shadow: 0 14px 32px rgba(10, 42, 28, 0.42);
    }
    #rhino-ai-panel {
      position: fixed;
      right: 22px;
      bottom: 148px;
      width: 370px;
      max-width: calc(100vw - 24px);
      height: 530px;
      max-height: calc(100vh - 170px);
      background: #fff;
      border-radius: 20px;
      box-shadow: 0 20px 55px rgba(0,0,0,0.22);
      border: 1px solid #e5e5e5;
      z-index: 9999;
      display: none;
      flex-direction: column;
      overflow: hidden;
      font-family: Inter, system-ui, -apple-system, sans-serif;
    }
    #rhino-ai-panel.open { display: flex; }
    .rai-header {
      background: #17402e;
      color: #fff;
      padding: 14px 16px;
      display: flex;
      align-items: center;
      justify-content: space-between;
    }
    .rai-title { font-size: 16px; font-weight: 700; margin: 0; }
    .rai-sub { font-size: 11.5px; color: rgba(255,255,255,0.82); margin-top: 2px; }
    .rai-close {
      background: rgba(255,255,255,0.14);
      border: none;
      color: #fff;
      width: 30px;
      height: 30px;
      border-radius: 50%;
      cursor: pointer;
      font-size: 16px;
    }
    .rai-messages {
      flex: 1;
      overflow-y: auto;
      padding: 14px;
      display: flex;
      flex-direction: column;
      gap: 10px;
      background: #fff;
    }
    .rai-msg {
      max-width: 86%;
      padding: 10px 13px;
      border-radius: 14px;
      font-size: 13.5px;
      line-height: 1.48;
      white-space: pre-wrap;
      word-wrap: break-word;
    }
    .rai-msg.ai { background: #f3f3f3; color: #111; align-self: flex-start; border-bottom-left-radius: 4px; }
    .rai-msg.user { background: #111; color: #fff; align-self: flex-end; border-bottom-right-radius: 4px; }
    .rai-chips {
      display: flex;
      gap: 6px;
      overflow-x: auto;
      padding: 0 12px 8px;
      scrollbar-width: none;
    }
    .rai-chip {
      flex: 0 0 auto;
      background: #f1f7f4;
      color: #17402e;
      border: 1px solid rgba(10,122,75,0.28);
      border-radius: 999px;
      padding: 6px 11px;
      font-size: 12px;
      font-weight: 600;
      cursor: pointer;
    }
    .rai-form {
      display: flex;
      gap: 8px;
      padding: 10px 12px;
      border-top: 1px solid #e5e5e5;
      background: #fff;
    }
    .rai-input {
      flex: 1;
      border: none;
      background: #f3f3f3;
      border-radius: 999px;
      padding: 10px 14px;
      font-size: 13.5px;
      outline: none;
      color: #111;
    }
    .rai-send {
      width: 40px;
      height: 40px;
      border-radius: 50%;
      border: none;
      background: #111;
      color: #fff;
      font-size: 18px;
      font-weight: 700;
      cursor: pointer;
    }
    @media (max-width: 480px) {
      #rhino-ai-launcher { right: 14px; bottom: 82px; padding: 10px 14px; font-size: 13px; }
      #rhino-ai-panel { right: 12px; bottom: 136px; height: 68vh; }
    }
  `;
  document.head.appendChild(style);

  const btn = document.createElement('button');
  btn.id = 'rhino-ai-launcher';
  btn.type = 'button';
  btn.innerHTML = '<span>✦</span><span>Rhino AI</span>';

  const panel = document.createElement('div');
  panel.id = 'rhino-ai-panel';
  panel.innerHTML = `
    <div class="rai-header">
      <div>
        <div class="rai-title">✦ Rhino AI</div>
        <div class="rai-sub">24/7 Northeast India Travel & Booking Guide</div>
      </div>
      <button class="rai-close" type="button" aria-label="Close Rhino AI">×</button>
    </div>
    <div class="rai-messages" id="rai-messages"></div>
    <div class="rai-chips" id="rai-chips">
      <button type="button" class="rai-chip">Plan 6-day Meghalaya trip</button>
      <button type="button" class="rai-chip">Sivasagar heritage guide</button>
      <button type="button" class="rai-chip">Car prices & fleet</button>
      <button type="button" class="rai-chip">Hotels & stays</button>
      <button type="button" class="rai-chip">Best time for Kaziranga</button>
    </div>
    <form class="rai-form" id="rai-form">
      <input class="rai-input" id="rai-input" placeholder="Ask about trips, stays, fares…" autocomplete="off" />
      <button class="rai-send" type="submit">↑</button>
    </form>
  `;

  document.body.appendChild(btn);
  document.body.appendChild(panel);

  const msgsEl = panel.querySelector('#rai-messages');
  const form = panel.querySelector('#rai-form');
  const input = panel.querySelector('#rai-input');
  const history = [];

  function addMessage(role, text) {
    const div = document.createElement('div');
    div.className = 'rai-msg ' + role;
    const escaped = String(text)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/\*\*(.*?)\*\*/g, '<strong>$1</strong>');
    div.innerHTML = escaped;
    msgsEl.appendChild(div);
    msgsEl.scrollTop = msgsEl.scrollHeight;
    return div;
  }

  addMessage(
    'ai',
    'Namaste! I’m **Rhino AI**, your 24/7 Northeast India travel & RhinoVoyage assistant.\n\nAsk me for **day-by-day guides**, **hotels & stays**, **car/package prices**, **permits (ILP)**, or any doubt about **booking & GST invoices**!'
  );

  async function sendMessage(text) {
    const q = text.trim();
    if (!q) return;
    input.value = '';
    addMessage('user', q);
    const thinking = addMessage('ai', 'Rhino AI is thinking…');

    try {
      const resp = await fetch(API_URL, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ message: q, history: history.slice(-6) })
      });
      const data = await resp.json();
      const reply = (data && data.reply)
        ? data.reply
        : 'Sorry, please try again or call our executive 24/7 at +91 9864820229.';
      thinking.remove();
      addMessage('ai', reply);
      history.push({ role: 'user', text: q }, { role: 'ai', text: reply });
    } catch (e) {
      thinking.remove();
      addMessage('ai', 'Connection issue — call our local executive 24/7 at **+91 9864820229**.');
    }
  }

  btn.addEventListener('click', () => {
    panel.classList.toggle('open');
    if (panel.classList.contains('open')) input.focus();
  });
  panel.querySelector('.rai-close').addEventListener('click', () => panel.classList.remove('open'));
  panel.querySelectorAll('.rai-chip').forEach(chip => {
    chip.addEventListener('click', () => sendMessage(chip.textContent));
  });
  form.addEventListener('submit', e => {
    e.preventDefault();
    sendMessage(input.value);
  });
})();
