(function () {
  const rawLang = (document.documentElement.lang || "en").toLowerCase().slice(0, 2);
  const lang = ["en", "fr", "de", "es", "ja"].includes(rawLang) ? rawLang : "en";

  // Mobile nav toggle
  const toggle = document.querySelector("[data-nav-toggle]");
  const nav = document.querySelector("[data-nav-links]");
  if (toggle && nav) {
    toggle.addEventListener("click", () => {
      nav.classList.toggle("open");
    });
  }

  // Close language dropdown on outside click or Escape
  const langDropdown = document.querySelector("[data-lang-dropdown]");
  if (langDropdown) {
    document.addEventListener("click", (ev) => {
      if (langDropdown.open && !langDropdown.contains(ev.target)) {
        langDropdown.open = false;
      }
    });
    document.addEventListener("keydown", (ev) => {
      if (ev.key === "Escape" && langDropdown.open) {
        langDropdown.open = false;
      }
    });
  }

  // Zero-dependency Web Audio piano synthesizer
  let audioCtx = null;
  function getAudioCtx() {
    if (!audioCtx) {
      const AC = window.AudioContext || window.webkitAudioContext;
      if (AC) audioCtx = new AC();
    }
    if (audioCtx && audioCtx.state === "suspended") {
      audioCtx.resume().catch(() => {});
    }
    return audioCtx;
  }

  function midiToFreq(midi) {
    return 440 * Math.pow(2, (midi - 69) / 12);
  }

  function playPianoNote(midi, startOffset, duration, peakGain) {
    const ctx = getAudioCtx();
    if (!ctx) return;
    const t0 = ctx.currentTime + (startOffset || 0);
    const freq = midiToFreq(midi);
    const master = ctx.createGain();
    const peak = peakGain || 0.16;

    master.gain.setValueAtTime(0.0001, t0);
    master.gain.linearRampToValueAtTime(peak, t0 + 0.014);
    master.gain.exponentialRampToValueAtTime(peak * 0.42, t0 + 0.14);
    master.gain.exponentialRampToValueAtTime(0.0001, t0 + duration);

    const osc1 = ctx.createOscillator();
    osc1.type = "triangle";
    osc1.frequency.setValueAtTime(freq, t0);

    const osc2 = ctx.createOscillator();
    osc2.type = "sine";
    osc2.frequency.setValueAtTime(freq * 2, t0);
    const g2 = ctx.createGain();
    g2.gain.setValueAtTime(0.24, t0);

    const osc3 = ctx.createOscillator();
    osc3.type = "sine";
    osc3.frequency.setValueAtTime(freq * 3, t0);
    const g3 = ctx.createGain();
    g3.gain.setValueAtTime(0.07, t0);

    osc1.connect(master);
    osc2.connect(g2);
    g2.connect(master);
    osc3.connect(g3);
    g3.connect(master);
    master.connect(ctx.destination);

    osc1.start(t0);
    osc2.start(t0);
    osc3.start(t0);
    osc1.stop(t0 + duration + 0.05);
    osc2.stop(t0 + duration + 0.05);
    osc3.stop(t0 + duration + 0.05);
  }

  function playMetreClick(accent, offset) {
    const ctx = getAudioCtx();
    if (!ctx) return;
    const t0 = ctx.currentTime + (offset || 0);
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();
    osc.type = "sine";
    const startFreq = accent === 2 ? 960 : accent === 1 ? 740 : 540;
    const peak = accent === 2 ? 0.22 : accent === 1 ? 0.15 : 0.08;
    osc.frequency.setValueAtTime(startFreq, t0);
    osc.frequency.exponentialRampToValueAtTime(startFreq * 0.42, t0 + 0.055);
    gain.gain.setValueAtTime(0.0001, t0);
    gain.gain.exponentialRampToValueAtTime(peak, t0 + 0.004);
    gain.gain.exponentialRampToValueAtTime(0.0001, t0 + 0.075);
    osc.connect(gain);
    gain.connect(ctx.destination);
    osc.start(t0);
    osc.stop(t0 + 0.09);
  }

  function pulsePlayingBtn(btn, ms) {
    if (!btn) return;
    btn.classList.add("is-playing");
    clearTimeout(btn._playTimer);
    btn._playTimer = setTimeout(() => btn.classList.remove("is-playing"), ms);
  }

  function playHeroAudio(id, btn) {
    if (id === "chord-ic") {
      // C4 - F4 - A4 arpeggio then gentle block chord
      playPianoNote(60, 0.0, 0.9, 0.11);
      playPianoNote(65, 0.16, 0.85, 0.11);
      playPianoNote(69, 0.32, 0.85, 0.11);
      playPianoNote(60, 0.68, 1.15, 0.10);
      playPianoNote(65, 0.68, 1.15, 0.10);
      playPianoNote(69, 0.68, 1.15, 0.10);
      pulsePlayingBtn(btn, 1650);
    } else if (id === "clarinet-bb") {
      // Written C5 (72) -> Sounding Bb4 (70)
      playPianoNote(72, 0.0, 0.55, 0.16);
      playPianoNote(70, 0.58, 0.95, 0.17);
      pulsePlayingBtn(btn, 1450);
    } else if (id === "alto-clef") {
      // Middle C (C4 = 60) with gentle harmonic bell
      playPianoNote(60, 0.0, 1.25, 0.18);
      pulsePlayingBtn(btn, 1200);
    } else if (id === "meter-54") {
      // 3 + 2 irregular quintuple pulse at ~120 bpm
      const beats = [2, 0, 0, 1, 0];
      const pitches = [60, 64, 67, 62, 65];
      beats.forEach((acc, i) => {
        playMetreClick(acc, i * 0.42);
        playPianoNote(pitches[i], i * 0.42, 0.34, acc === 2 ? 0.11 : acc === 1 ? 0.085 : 0.055);
      });
      pulsePlayingBtn(btn, 2150);
    }
  }

  // Zero-dependency inline SVG engraved stave renderer
  const TREBLE_CLEF_SVG = `
    <g transform="translate(26, 20) scale(0.92)" fill="none" stroke="#18181B" stroke-linecap="round" stroke-linejoin="round">
      <path d="M12 52 C4 50 1 42 5 35 C9 29 19 30 20 39 C21 46 15 51 10 49 C12 45 14 39 14 32 C14 14 11 2 7 0 C4 2 4 12 7 21 C11 32 13 48 13 60 C13 66 8 69 4 66 C2 64 2 60 5 59 C8 58 10 61 9 64" stroke-width="2.55"/>
    </g>`;

  const ALTO_CLEF_SVG = `
    <g transform="translate(24, 26)" fill="#18181B" stroke="#18181B" stroke-linecap="round" stroke-linejoin="round">
      <rect x="0" y="0" width="4.4" height="48" rx="0.8"/>
      <rect x="8.5" y="0" width="2" height="48"/>
      <path d="M11 24 C16 24 22 20 23 12 C24 5 19 1 14 3 C12 4 11 6 12 8 C14 9 16 7 15 6 C17 5 20 7 19 13 C18 19 14 22 10 24 C14 26 18 29 19 35 C20 41 17 43 15 42 C16 41 14 39 12 40 C11 42 12 44 14 45 C19 47 24 43 23 36 C22 28 16 24 11 24 Z" stroke-width="1"/>
    </g>`;

  const FLAT_GLYPH = (x, y) =>
    `<g transform="translate(${x}, ${y})" fill="none" stroke="#18181B" stroke-width="1.9" stroke-linecap="round">
      <path d="M0 -18 V6"/>
      <path d="M0 0 C5 -5 9 -2 8 3 C7 7 3 8 0 6" fill="none"/>
    </g>`;

  const NOTE_OVAL = (cx, cy, hollow) =>
    hollow
      ? `<ellipse cx="${cx}" cy="${cy}" rx="7.6" ry="5.2" transform="rotate(-17 ${cx} ${cy})" fill="#FAF9F6" stroke="#18181B" stroke-width="2.5"/>`
      : `<ellipse cx="${cx}" cy="${cy}" rx="6.8" ry="4.9" transform="rotate(-17 ${cx} ${cy})" fill="#18181B"/>`;

  function buildStaveLines(startX, endX) {
    let s = "";
    for (let i = 0; i < 5; i++) {
      const y = 26 + i * 12;
      s += `<line x1="${startX}" y1="${y}" x2="${endX}" y2="${y}" stroke="#52525B" stroke-width="1.2"/>`;
    }
    return s;
  }

  function renderHeroStave(container, id, state) {
    // state: "neutral" | "amber" | "sage"
    const ringColor = state === "sage" ? "#2E6F4E" : state === "amber" ? "#D97706" : "transparent";
    const ringFill = state === "sage" ? "rgba(46, 111, 78, 0.12)" : state === "amber" ? "rgba(245, 158, 11, 0.15)" : "none";
    const ringStrokeW = state === "neutral" ? 0 : 2.6;
    const ringCls = state === "neutral" ? "" : ` hero-diag-ring is-${state}`;

    let body = "";
    if (id === "chord-ic") {
      // F major key sig (Bb on line 3 y=50), stacked chord C4 (86 ledger), F4 (68), A4 (56)
      const cx = 192;
      body = `
        ${buildStaveLines(18, 342)}
        ${TREBLE_CLEF_SVG}
        ${FLAT_GLYPH(70, 48)}
        <rect x="${cx - 22}" y="44" width="44" height="54" rx="22" fill="${ringFill}" stroke="${ringColor}" stroke-width="${ringStrokeW}" class="${ringCls}"/>
        <line x1="${cx - 15}" y1="86" x2="${cx + 15}" y2="86" stroke="#18181B" stroke-width="1.7"/>
        ${NOTE_OVAL(cx, 56, true)}
        ${NOTE_OVAL(cx, 68, true)}
        ${NOTE_OVAL(cx, 86, true)}
        <line x1="342" y1="26" x2="342" y2="74" stroke="#18181B" stroke-width="1.6"/>
        <line x1="336" y1="26" x2="336" y2="74" stroke="#18181B" stroke-width="1"/>`;
    } else if (id === "clarinet-bb") {
      // Treble clef + written C5 (space 3, y=44)
      const cx = 190;
      body = `
        ${buildStaveLines(18, 342)}
        ${TREBLE_CLEF_SVG}
        <circle cx="${cx}" cy="44" r="21" fill="${ringFill}" stroke="${ringColor}" stroke-width="${ringStrokeW}" class="${ringCls}"/>
        ${NOTE_OVAL(cx, 44, true)}
        <line x1="342" y1="26" x2="342" y2="74" stroke="#18181B" stroke-width="1.6"/>
        <line x1="336" y1="26" x2="336" y2="74" stroke="#18181B" stroke-width="1"/>`;
    } else if (id === "alto-clef") {
      // Alto clef + note on middle line 3 (y=50 = Middle C)
      const cx = 190;
      body = `
        ${buildStaveLines(18, 342)}
        ${ALTO_CLEF_SVG}
        <circle cx="${cx}" cy="50" r="21" fill="${ringFill}" stroke="${ringColor}" stroke-width="${ringStrokeW}" class="${ringCls}"/>
        ${NOTE_OVAL(cx, 50, true)}
        <line x1="342" y1="26" x2="342" y2="74" stroke="#18181B" stroke-width="1.6"/>
        <line x1="336" y1="26" x2="336" y2="74" stroke="#18181B" stroke-width="1"/>`;
    } else if (id === "meter-54") {
      // Treble clef + stacked 5/4 + 5 crotchets grouped 3 + 2
      const xs = [132, 174, 216, 266, 308];
      const ys = [68, 62, 56, 62, 50];
      const notes = xs
        .map(
          (nx, i) => `
          ${NOTE_OVAL(nx, ys[i], false)}
          <line x1="${nx + 6.2}" y1="${ys[i]}" x2="${nx + 6.2}" y2="${ys[i] - 32}" stroke="#18181B" stroke-width="1.8"/>`
        )
        .join("");
      body = `
        ${buildStaveLines(18, 342)}
        ${TREBLE_CLEF_SVG}
        <rect x="66" y="21" width="32" height="58" rx="9" fill="${ringFill}" stroke="${ringColor}" stroke-width="${ringStrokeW}" class="${ringCls}"/>
        <text x="82" y="47" text-anchor="middle" font-family="Source Serif 4, Georgia, serif" font-size="27" font-weight="700" fill="#18181B">5</text>
        <text x="82" y="72" text-anchor="middle" font-family="Source Serif 4, Georgia, serif" font-size="27" font-weight="700" fill="#18181B">4</text>
        <line x1="242" y1="22" x2="242" y2="78" stroke="#A65F07" stroke-width="1" stroke-dasharray="3 3" opacity="0.55"/>
        ${notes}
        <line x1="342" y1="26" x2="342" y2="74" stroke="#18181B" stroke-width="2.4"/>
        <line x1="336" y1="26" x2="336" y2="74" stroke="#18181B" stroke-width="1.1"/>`;
    }

    container.innerHTML = `<svg viewBox="0 0 360 108" class="hero-stave-svg" role="img" aria-label="Musical stave notation">${body}</svg>`;
  }

  // Hero Interactive Demo Controller (Zero External Dependencies)
  const heroDemo = document.querySelector("[data-hero-demo]");
  if (heroDemo) {
    const payloadEl = heroDemo.querySelector("[data-hero-questions]");
    const staveEl = heroDemo.querySelector("[data-hero-stave]");
    const metaEl = heroDemo.querySelector("[data-hero-meta]");
    const qEl = heroDemo.querySelector("[data-hero-question]");
    const staveLabelEl = heroDemo.querySelector("[data-hero-stave-label]");
    const hearBtn = heroDemo.querySelector("[data-hero-hear]");
    const hearLabelEl = heroDemo.querySelector("[data-hero-hear-label]");
    const nextBtn = heroDemo.querySelector("[data-hero-next]");
    const choicesWrap = heroDemo.querySelector("[data-hero-choices]");
    const feedbackEl = heroDemo.querySelector("[data-hero-feedback]");
    const unlockEl = heroDemo.querySelector("[data-hero-unlock]");

    if (payloadEl && staveEl) {
      const cfg = JSON.parse(payloadEl.textContent || "{}");
      const questions = cfg.questions || [];
      let currentIdx = 0;

      const render = (idx) => {
        const q = questions[idx];
        if (!q) return;
        if (metaEl) metaEl.textContent = q.meta;
        if (qEl) qEl.textContent = q.question;
        if (staveLabelEl) staveLabelEl.textContent = q.staveLabel;
        if (hearLabelEl) hearLabelEl.textContent = q.hearLabel;
        if (feedbackEl) {
          feedbackEl.hidden = true;
          feedbackEl.textContent = "";
        }
        if (unlockEl) unlockEl.hidden = true;

        renderHeroStave(staveEl, q.id, "neutral");

        if (choicesWrap) {
          choicesWrap.innerHTML = "";
          q.choices.forEach((choice) => {
            const btn = document.createElement("button");
            btn.type = "button";
            btn.className = "choice-btn hero-choice-btn";
            const strong = document.createElement("strong");
            strong.className = "hero-choice-main";
            strong.textContent = choice.label;
            const sub = document.createElement("span");
            sub.className = "hero-choice-sub";
            sub.textContent = choice.sub;
            btn.appendChild(strong);
            btn.appendChild(sub);

            btn.addEventListener("click", () => {
              choicesWrap.querySelectorAll("button").forEach((b) => b.classList.remove("correct", "wrong"));
              if (choice.correct) {
                btn.classList.add("correct");
                renderHeroStave(staveEl, q.id, "sage");
                if (feedbackEl) {
                  feedbackEl.className = "hint-box hero-feedback success";
                  feedbackEl.innerHTML = "";
                  const pfx = document.createElement("strong");
                  pfx.textContent = `${cfg.successPrefix} `;
                  feedbackEl.appendChild(pfx);
                  feedbackEl.appendChild(document.createTextNode(choice.feedback));
                  feedbackEl.hidden = false;
                }
                if (unlockEl) unlockEl.hidden = false;
                playHeroAudio(q.id, hearBtn);
              } else {
                btn.classList.add("wrong");
                renderHeroStave(staveEl, q.id, "amber");
                if (feedbackEl) {
                  feedbackEl.className = "hint-box hero-feedback";
                  feedbackEl.innerHTML = "";
                  const pfx = document.createElement("strong");
                  pfx.textContent = `${cfg.hintPrefix} `;
                  feedbackEl.appendChild(pfx);
                  feedbackEl.appendChild(document.createTextNode(choice.feedback));
                  feedbackEl.hidden = false;
                }
              }
            });
            choicesWrap.appendChild(btn);
          });
        }
      };

      if (hearBtn) {
        hearBtn.addEventListener("click", () => {
          const q = questions[currentIdx];
          if (q) playHeroAudio(q.id, hearBtn);
        });
      }
      if (nextBtn) {
        nextBtn.addEventListener("click", () => {
          currentIdx = (currentIdx + 1) % questions.length;
          render(currentIdx);
        });
      }
      render(0);
    }
  }

  // Desktop QR Download Modal Controller
  const qrModal = document.querySelector("[data-qr-modal]");
  if (qrModal) {
    let lastFocus = null;
    const openModal = () => {
      lastFocus = document.activeElement;
      qrModal.hidden = false;
      document.body.classList.add("modal-open");
      const closeBtn = qrModal.querySelector("[data-qr-close]");
      if (closeBtn) closeBtn.focus();
    };
    const closeModal = () => {
      qrModal.hidden = true;
      document.body.classList.remove("modal-open");
      if (lastFocus && typeof lastFocus.focus === "function") lastFocus.focus();
    };

    document.querySelectorAll("[data-qr-open]").forEach((btn) => {
      btn.addEventListener("click", openModal);
    });
    const closeBtn = qrModal.querySelector("[data-qr-close]");
    if (closeBtn) closeBtn.addEventListener("click", closeModal);
    qrModal.addEventListener("click", (ev) => {
      if (ev.target === qrModal) closeModal();
    });
    document.addEventListener("keydown", (ev) => {
      if (ev.key === "Escape" && !qrModal.hidden) closeModal();
    });

    const copyBtn = qrModal.querySelector("[data-qr-copy]");
    if (copyBtn) {
      copyBtn.addEventListener("click", async () => {
        const url = copyBtn.getAttribute("data-qr-copy");
        const copiedText = copyBtn.getAttribute("data-qr-copied") || "Copied!";
        const origText = copyBtn.getAttribute("data-qr-copy-label") || copyBtn.textContent;
        try {
          await navigator.clipboard.writeText(url);
        } catch {
          const inp = document.createElement("input");
          inp.value = url;
          document.body.appendChild(inp);
          inp.select();
          document.execCommand("copy");
          document.body.removeChild(inp);
        }
        copyBtn.textContent = copiedText;
        setTimeout(() => {
          copyBtn.textContent = origText;
        }, 2000);
      });
    }
  }

  // Sticky Mobile Bottom CTA Pill (shows after hero exits viewport on mobile)
  const stickyCta = document.querySelector("[data-sticky-cta]");
  const heroEl = document.querySelector(".hero");
  const footerEl = document.querySelector(".site-footer");
  if (stickyCta && heroEl) {
    let dismissed = false;
    try {
      dismissed = sessionStorage.getItem("chromaticly-cta-dismissed") === "1";
    } catch {}
    let heroVisible = true;
    let footerVisible = false;

    const updateSticky = () => {
      const show = !dismissed && !heroVisible && !footerVisible;
      stickyCta.hidden = !show;
    };

    if ("IntersectionObserver" in window) {
      const heroObs = new IntersectionObserver(
        (entries) => {
          heroVisible = entries[0].isIntersecting;
          updateSticky();
        },
        { threshold: 0.08 }
      );
      heroObs.observe(heroEl);

      if (footerEl) {
        const footObs = new IntersectionObserver(
          (entries) => {
            footerVisible = entries[0].isIntersecting;
            updateSticky();
          },
          { threshold: 0.05 }
        );
        footObs.observe(footerEl);
      }
    }

    const dismissBtn = stickyCta.querySelector("[data-sticky-dismiss]");
    if (dismissBtn) {
      dismissBtn.addEventListener("click", () => {
        dismissed = true;
        try {
          sessionStorage.setItem("chromaticly-cta-dismissed", "1");
        } catch {}
        updateSticky();
      });
    }
  }

  // UCAS Music Tariff Calculator (Grade 6-8 Theory + Practical)
  const ucasForm = document.querySelector("[data-ucas-form]");
  if (ucasForm) {
    const tariff = {
      none: { Pass: 0, Merit: 0, Distinction: 0 },
      "6": { Pass: 8, Merit: 10, Distinction: 12 },
      "7": { Pass: 12, Merit: 14, Distinction: 16 },
      "8": { Pass: 18, Merit: 24, Distinction: 30 },
    };
    const theoryTariff = {
      none: { Pass: 0, Merit: 0, Distinction: 0 },
      "6": { Pass: 4, Merit: 5, Distinction: 6 },
      "7": { Pass: 6, Merit: 7, Distinction: 8 },
      "8": { Pass: 8, Merit: 9, Distinction: 10 },
    };
    const updateUCAS = () => {
      const pGrade = document.getElementById("ucas-practical-grade").value;
      const pResult = document.getElementById("ucas-practical-result").value;
      const tGrade = document.getElementById("ucas-theory-grade").value;
      const tResult = document.getElementById("ucas-theory-result").value;
      const pPts = tariff[pGrade][pResult] || 0;
      const tPts = theoryTariff[tGrade][tResult] || 0;
      document.getElementById("ucas-practical-pts").textContent = pPts;
      document.getElementById("ucas-theory-pts").textContent = tPts;
      document.getElementById("ucas-total-pts").textContent = pPts + tPts;
    };
    ucasForm.addEventListener("change", updateUCAS);
    updateUCAS();
  }

  // Key Signature & Relative Minor Finder (+ Hear Tonic Triad)
  const keysigSelect = document.getElementById("keysig-select");
  if (keysigSelect) {
    const keyData = {
      "0":  { major: "C Major",  minor: "A Minor",   acc: "0 ♯ / 0 ♭", leading: "G → G♯", abc: "K:C\nC4 |]", midi: 60 },
      "1s": { major: "G Major",  minor: "E Minor",   acc: "F♯ (1♯)", leading: "D → D♯", abc: "K:G\nG4 |]", midi: 67 },
      "2s": { major: "D Major",  minor: "B Minor",   acc: "F♯, C♯ (2♯)", leading: "A → A♯", abc: "K:D\nD4 |]", midi: 62 },
      "3s": { major: "A Major",  minor: "F♯ Minor",  acc: "F♯, C♯, G♯ (3♯)", leading: "E → E♯", abc: "K:A\nA4 |]", midi: 69 },
      "4s": { major: "E Major",  minor: "C♯ Minor",  acc: "F♯, C♯, G♯, D♯ (4♯)", leading: "B → B♯", abc: "K:E\nE4 |]", midi: 64 },
      "5s": { major: "B Major",  minor: "G♯ Minor",  acc: "F♯, C♯, G♯, D♯, A♯ (5♯)", leading: "F♯ → F𝄪", abc: "K:B\nB4 |]", midi: 59 },
      "6s": { major: "F♯ Major", minor: "D♯ Minor",  acc: "F♯, C♯, G♯, D♯, A♯, E♯ (6♯)", leading: "C♯ → C𝄪", abc: "K:F#\nF4 |]", midi: 66 },
      "1f": { major: "F Major",  minor: "D Minor",   acc: "B♭ (1♭)", leading: "C → C♯", abc: "K:F\nF4 |]", midi: 65 },
      "2f": { major: "B♭ Major", minor: "G Minor",   acc: "B♭, E♭ (2♭)", leading: "F → F♯", abc: "K:Bb\nB4 |]", midi: 58 },
      "3f": { major: "E♭ Major", minor: "C Minor",   acc: "B♭, E♭, A♭ (3♭)", leading: "B♭ → B♮", abc: "K:Eb\nE4 |]", midi: 63 },
      "4f": { major: "A♭ Major", minor: "F Minor",   acc: "B♭, E♭, A♭, D♭ (4♭)", leading: "E♭ → E♮", abc: "K:Ab\nA4 |]", midi: 68 },
      "5f": { major: "D♭ Major", minor: "B♭ Minor",  acc: "B♭, E♭, A♭, D♭, G♭ (5♭)", leading: "A♭ → A♮", abc: "K:Db\nD4 |]", midi: 61 },
      "6f": { major: "G♭ Major", minor: "E♭ Minor",  acc: "B♭, E♭, A♭, D♭, G♭, C♭ (6♭)", leading: "D♭ → D♮", abc: "K:Gb\nG4 |]", midi: 66 },
    };
    const formatAccHtml = (text) => text.replace(/([♭♯𝄪𝄫♮])/g, '<span class="acc">$1</span>');
    const ksStaveEl = document.getElementById("ks-stave");
    const tipTemplates = {
      en: (m, l) => `In ${m} harmonic minor, raise the 7th degree (${l}) with an accidental.`,
      fr: (m, l) => `En ${m} harmonique, haussez le 7e degré (${l}) avec une altération accidentelle.`,
      de: (m, l) => `In harmonisch ${m} wird die 7. Stufe (${l}) mit einem Versetzungszeichen erhöht.`,
      es: (m, l) => `En ${m} armónica, altera ascendentemente el 7.º grado (${l}).`,
      ja: (m, l) => `${m} の和声的短音階では、第7音（${l}）を臨時記号で半音上げます。`,
    };
    const renderKeySigStave = (abcKey) => {
      if (!ksStaveEl || !window.ABCJS) return;
      ksStaveEl.innerHTML = "";
      window.ABCJS.renderAbc("ks-stave", `X:1\nL:1/4\n${abcKey}`, {
        responsive: "resize",
        staffwidth: 300,
        paddingtop: 4,
        paddingbottom: 4,
        paddingleft: 4,
        paddingright: 4,
        foregroundColor: "#18181B",
      });
    };
    const updateKeySig = () => {
      const d = keyData[keysigSelect.value];
      if (!d) return;
      document.getElementById("ks-major").innerHTML = formatAccHtml(d.major);
      document.getElementById("ks-minor").innerHTML = formatAccHtml(d.minor);
      document.getElementById("ks-accidentals").textContent = d.acc;
      document.getElementById("ks-tip").textContent = (tipTemplates[lang] || tipTemplates.en)(d.minor, d.leading);
      renderKeySigStave(d.abc);
    };
    const ksHearBtn = document.querySelector("[data-ks-hear]");
    if (ksHearBtn) {
      ksHearBtn.addEventListener("click", () => {
        const d = keyData[keysigSelect.value];
        if (!d) return;
        playPianoNote(d.midi, 0.0, 0.9, 0.11);
        playPianoNote(d.midi + 4, 0.1, 0.85, 0.10);
        playPianoNote(d.midi + 7, 0.2, 0.85, 0.10);
        pulsePlayingBtn(ksHearBtn, 1000);
      });
    }
    const bootKeySigAbc = () => {
      if (window.ABCJS) updateKeySig();
      else setTimeout(bootKeySigAbc, 50);
    };
    keysigSelect.addEventListener("change", updateKeySig);
    updateKeySig();
    bootKeySigAbc();
  }

  // Transposing Instruments Calculator (+ Hear Both Pitches)
  const trTool = document.querySelector("[data-transpose-tool]");
  if (trTool) {
    const pitchMap = { "C": 0, "C#": 1, "Db": 1, "D": 2, "Eb": 3, "E": 4, "F": 5, "F#": 6, "G": 7, "Ab": 8, "A": 9, "Bb": 10, "B": 11 };
    const sharpNames = ["C", "C♯", "D", "E♭", "E", "F", "F♯", "G", "A♭", "A", "B♭", "B"];
    const displayNote = (n) => n.replace("#", "♯").replace("b", "♭");
    const instRules = {
      bb: {
        semitones: 2,
        name: { en: "Clarinet / Trumpet in B♭", fr: "Clarinette / Trompette en Si♭", de: "Klarinette / Trompete in B", es: "Clarinete / Trompeta en Si♭", ja: "B♭クラリネット／トランペット" },
        interval: { en: "major 2nd", fr: "seconde majeure", de: "große Sekunde", es: "2.ª mayor", ja: "長2度" },
      },
      a: {
        semitones: 3,
        name: { en: "Clarinet in A", fr: "Clarinette en La", de: "Klarinette in A", es: "Clarinete en La", ja: "Aクラリネット" },
        interval: { en: "minor 3rd", fr: "tierce mineure", de: "kleine Terz", es: "3.ª menor", ja: "短3度" },
      },
      f: {
        semitones: 7,
        name: { en: "French Horn / Cor Anglais in F", fr: "Cor / Cor anglais en Fa", de: "Horn / Englischhorn in F", es: "Trompa / Corno inglés en Fa", ja: "Fホルン／コーラングレ" },
        interval: { en: "perfect 5th", fr: "quinte juste", de: "reine Quinte", es: "5.ª justa", ja: "完全5度" },
      },
      eb: {
        semitones: 9,
        name: { en: "Alto Saxophone in E♭", fr: "Saxophone alto en Mi♭", de: "Altsaxophon in Es", es: "Saxofón alto en Mi♭", ja: "E♭アルトサックス" },
        interval: { en: "major 6th", fr: "sixte majeure", de: "große Sexte", es: "6.ª mayor", ja: "長6度" },
      },
    };
    const expTemplates = {
      en: {
        sounding: (n, iv, w, o) => `${n} sounds a <strong>${iv} lower</strong> than written. Written <strong>${w}</strong> sounds concert <strong>${o}</strong>.`,
        written: (n, iv, w, o) => `To sound concert <strong>${w}</strong> on ${n}, write a <strong>${iv} higher</strong>: <strong>${o}</strong>.`,
      },
      fr: {
        sounding: (n, iv, w, o) => `${n} sonne une <strong>${iv} plus bas</strong> que l'écrit. <strong>${w}</strong> écrit sonne <strong>${o}</strong>.`,
        written: (n, iv, w, o) => `Pour faire sonner <strong>${w}</strong> sur ${n}, écrivez une <strong>${iv} plus haut</strong> : <strong>${o}</strong>.`,
      },
      de: {
        sounding: (n, iv, w, o) => `${n} klingt eine <strong>${iv} tiefer</strong> als notiert. Notiertes <strong>${w}</strong> klingt als <strong>${o}</strong>.`,
        written: (n, iv, w, o) => `Damit auf ${n} klingend <strong>${w}</strong> erklingt, eine <strong>${iv} höher</strong> notieren: <strong>${o}</strong>.`,
      },
      es: {
        sounding: (n, iv, w, o) => `${n} suena una <strong>${iv} más grave</strong> que lo escrito. <strong>${w}</strong> escrito suena <strong>${o}</strong>.`,
        written: (n, iv, w, o) => `Para que suene <strong>${w}</strong> en ${n}, escribe una <strong>${iv} más aguda</strong>: <strong>${o}</strong>.`,
      },
      ja: {
        sounding: (n, iv, w, o) => `${n} は記譜より <strong>${iv}低く</strong> 鳴ります。記譜 <strong>${w}</strong> は実音 <strong>${o}</strong> です。`,
        written: (n, iv, w, o) => `${n} で実音 <strong>${w}</strong> を鳴らすには、<strong>${iv}高く</strong> 記譜します：<strong>${o}</strong>。`,
      },
    };
    let lastMidiPair = [72, 70];
    const updateTranspose = () => {
      const instKey = document.getElementById("tr-instrument").value;
      const dir = document.getElementById("tr-direction").value;
      const note = document.getElementById("tr-note").value;
      const rule = instRules[instKey];
      const base = pitchMap[note];
      const shifted = dir === "to-sounding" ? (base - rule.semitones + 12) % 12 : (base + rule.semitones) % 12;
      const startMidi = 60 + base + (base < 5 ? 12 : 0);
      const endMidi = dir === "to-sounding" ? startMidi - rule.semitones : startMidi + rule.semitones;
      lastMidiPair = [startMidi, endMidi];

      const outNote = sharpNames[shifted];
      document.getElementById("tr-result").innerHTML = outNote.replace(/([♭♯])/g, '<span class="acc">$1</span>');
      const exp = document.getElementById("tr-explanation");
      const tpl = expTemplates[lang] || expTemplates.en;
      const name = rule.name[lang] || rule.name.en;
      const iv = rule.interval[lang] || rule.interval.en;
      exp.innerHTML = dir === "to-sounding" ? tpl.sounding(name, iv, displayNote(note), outNote) : tpl.written(name, iv, displayNote(note), outNote);
    };
    const trHearBtn = document.querySelector("[data-tr-hear]");
    if (trHearBtn) {
      trHearBtn.addEventListener("click", () => {
        playPianoNote(lastMidiPair[0], 0.0, 0.55, 0.15);
        playPianoNote(lastMidiPair[1], 0.55, 0.9, 0.16);
        pulsePlayingBtn(trHearBtn, 1400);
      });
    }
    trTool.addEventListener("change", updateTranspose);
    updateTranspose();
  }

  // UK/US Note-Value & Italian/French/German Terms Glossary Filter + Category & Grade Pills
  const glossarySearch = document.querySelector("[data-glossary-search]");
  const glossaryRows = document.querySelectorAll("[data-glossary-row]");
  const glossaryFilterWrap = document.querySelector("[data-glossary-filters]");
  const glossaryGradeWrap = document.querySelector("[data-glossary-grade-filters]");
  const glossaryCountEl = document.querySelector("[data-glossary-count]");
  let activeGlossaryCat = "all";
  let activeGlossaryGrade = "all";

  const applyGlossaryFilter = () => {
    const q = glossarySearch ? glossarySearch.value.trim().toLowerCase() : "";
    let shown = 0;
    glossaryRows.forEach((row) => {
      const cat = row.getAttribute("data-cat");
      const grade = row.getAttribute("data-grade");
      const matchesCat = activeGlossaryCat === "all" || cat === activeGlossaryCat;
      const matchesGrade = activeGlossaryGrade === "all" || grade === activeGlossaryGrade;
      const matchesText = row.textContent.toLowerCase().includes(q);
      const visible = matchesCat && matchesGrade && matchesText;
      row.style.display = visible ? "" : "none";
      if (visible) shown += 1;
    });
    if (glossaryCountEl) {
      glossaryCountEl.textContent = `Showing ${shown} of ${glossaryRows.length} terms`;
    }
  };

  if (glossaryFilterWrap) {
    glossaryFilterWrap.querySelectorAll("button[data-cat]").forEach((btn) => {
      btn.addEventListener("click", () => {
        activeGlossaryCat = btn.getAttribute("data-cat");
        glossaryFilterWrap.querySelectorAll("button").forEach((b) => {
          b.classList.remove("btn-primary");
          b.classList.add("btn-secondary");
        });
        btn.classList.remove("btn-secondary");
        btn.classList.add("btn-primary");
        applyGlossaryFilter();
      });
    });
  }
  if (glossaryGradeWrap) {
    glossaryGradeWrap.querySelectorAll("button[data-grade]").forEach((btn) => {
      btn.addEventListener("click", () => {
        activeGlossaryGrade = btn.getAttribute("data-grade");
        glossaryGradeWrap.querySelectorAll("button").forEach((b) => {
          b.classList.remove("btn-primary");
          b.classList.add("btn-secondary");
        });
        btn.classList.remove("btn-secondary");
        btn.classList.add("btn-primary");
        applyGlossaryFilter();
      });
    });
  }
  if (glossarySearch && glossaryRows.length) {
    glossarySearch.addEventListener("input", applyGlossaryFilter);
  }

  // Generic abcjs stave renderer for reference pages
  const genericStaves = document.querySelectorAll("[data-abc-render]");
  if (genericStaves.length) {
    const renderGenericStaves = () => {
      if (!window.ABCJS) {
        setTimeout(renderGenericStaves, 60);
        return;
      }
      genericStaves.forEach((el) => {
        const abc = el.getAttribute("data-abc");
        if (!abc) return;
        const staffwidth = parseInt(el.getAttribute("data-staffwidth") || "440", 10);
        const padAttr = el.getAttribute("data-padding");
        const pad = padAttr !== null ? parseInt(padAttr, 10) : 6;
        el.innerHTML = "";
        window.ABCJS.renderAbc(el, abc, {
          responsive: "resize",
          staffwidth,
          paddingtop: pad,
          paddingbottom: pad,
          paddingleft: pad,
          paddingright: pad,
          foregroundColor: "#18181B",
        });
      });
    };
    renderGenericStaves();
  }

  // 5-Question Grade 5 Readiness Check (grade-5-guide)
  const quizContainer = document.querySelector("[data-readiness-quiz]");
  if (quizContainer) {
    const scoreEl = document.getElementById("quiz-score");
    const answered = new Set();
    let correctCount = 0;
    const quizLabels = {
      en: { ok: "Correct — ", no: "Check this: ", suffix: "answered" },
      fr: { ok: "Exact — ", no: "À vérifier : ", suffix: "réponses" },
      de: { ok: "Richtig — ", no: "Hinweis: ", suffix: "beantwortet" },
      es: { ok: "Correcto — ", no: "Revisa esto: ", suffix: "respondidas" },
      ja: { ok: "正解 — ", no: "確認：", suffix: "問回答" },
    };
    const ql = quizLabels[lang] || quizLabels.en;

    quizContainer.querySelectorAll("[data-q-index]").forEach((qBlock) => {
      const qIdx = qBlock.getAttribute("data-q-index");
      const fb = qBlock.querySelector("[data-q-feedback]");
      qBlock.querySelectorAll("button[data-q-correct]").forEach((btn) => {
        btn.addEventListener("click", () => {
          if (answered.has(qIdx)) return;
          answered.add(qIdx);
          const ok = btn.getAttribute("data-q-correct") === "true";
          if (ok) {
            correctCount += 1;
            btn.classList.add("correct");
            fb.className = "hint-box success";
            fb.textContent = ql.ok + btn.getAttribute("data-q-explain");
          } else {
            btn.classList.add("wrong");
            fb.className = "hint-box";
            fb.textContent = ql.no + btn.getAttribute("data-q-explain");
          }
          fb.hidden = false;
          if (scoreEl) {
            scoreEl.textContent = `${correctCount} / 5 (${answered.size} ${ql.suffix})`;
          }
        });
      });
    });
  }
})();
