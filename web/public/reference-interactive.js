(function () {
  // Lightweight Web Audio synth (lazily created on first user click)
  let audioCtx = null;
  function getCtx() {
    if (!audioCtx) {
      const AC = window.AudioContext || window.webkitAudioContext;
      if (AC) audioCtx = new AC();
    }
    if (audioCtx && audioCtx.state === "suspended") audioCtx.resume();
    return audioCtx;
  }

  function playTone(freq, startOffset, duration, gainPeak) {
    const ctx = getCtx();
    if (!ctx) return;
    const t0 = ctx.currentTime + (startOffset || 0);
    const osc1 = ctx.createOscillator();
    const osc2 = ctx.createOscillator();
    const gain = ctx.createGain();
    osc1.type = "triangle";
    osc2.type = "sine";
    osc1.frequency.setValueAtTime(freq, t0);
    osc2.frequency.setValueAtTime(freq * 2, t0);
    const peak = gainPeak || 0.14;
    gain.gain.setValueAtTime(0.0001, t0);
    gain.gain.exponentialRampToValueAtTime(peak, t0 + 0.018);
    gain.gain.exponentialRampToValueAtTime(0.0001, t0 + duration);
    const subGain = ctx.createGain();
    subGain.gain.setValueAtTime(0.22, t0);
    osc1.connect(gain);
    osc2.connect(subGain);
    subGain.connect(gain);
    gain.connect(ctx.destination);
    osc1.start(t0);
    osc2.start(t0);
    osc1.stop(t0 + duration + 0.04);
    osc2.stop(t0 + duration + 0.04);
  }

  function playChord(freqs, startOffset, duration) {
    freqs.forEach((f) => playTone(f, startOffset, duration, 0.085));
  }

  function playClick(accentLevel, startOffset) {
    const ctx = getCtx();
    if (!ctx) return;
    const t0 = ctx.currentTime + (startOffset || 0);
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();
    osc.type = "sine";
    const freq = accentLevel === 2 ? 980 : accentLevel === 1 ? 740 : 540;
    const peak = accentLevel === 2 ? 0.24 : accentLevel === 1 ? 0.16 : 0.09;
    osc.frequency.setValueAtTime(freq, t0);
    osc.frequency.exponentialRampToValueAtTime(freq * 0.45, t0 + 0.055);
    gain.gain.setValueAtTime(0.0001, t0);
    gain.gain.exponentialRampToValueAtTime(peak, t0 + 0.004);
    gain.gain.exponentialRampToValueAtTime(0.0001, t0 + 0.065);
    osc.connect(gain);
    gain.connect(ctx.destination);
    osc.start(t0);
    osc.stop(t0 + 0.08);
  }

  function semiToFreq(semi) {
    return 261.63 * Math.pow(2, semi / 12);
  }

  // 1. Circle of Fifths
  const cof = document.querySelector("[data-cof-widget]");
  if (cof) {
    let activeFreqs = [261.63, 329.63, 392.0];
    const wedges = cof.querySelectorAll("[data-cof-wedge]");
    const selectWedge = (w) => {
      wedges.forEach((x) => x.classList.remove("is-active"));
      w.classList.add("is-active");
      const k = JSON.parse(w.getAttribute("data-key-json"));
      activeFreqs = k.freqs;
      cof.querySelector("[data-cof-major]").textContent = `${k.major} Major`;
      cof.querySelector("[data-cof-minor]").textContent = `Relative minor: ${k.minor}`;
      cof.querySelector("[data-cof-grade]").textContent = k.grade;
      cof.querySelector("[data-cof-acc]").textContent = k.acc;
      cof.querySelector("[data-cof-triad]").textContent = k.triad;
      cof.querySelector("[data-cof-order]").textContent = k.order;
      cof.querySelector("[data-cof-leading]").textContent = k.leading;
      cof.querySelector("[data-cof-center-acc]").textContent = k.acc;
      cof.querySelector("[data-cof-center-grade]").textContent = k.grade;
    };
    wedges.forEach((w) => {
      w.addEventListener("click", () => {
        selectWedge(w);
        playChord(activeFreqs, 0, 0.9);
      });
      w.addEventListener("keydown", (e) => {
        if (e.key === "Enter" || e.key === " ") {
          e.preventDefault();
          selectWedge(w);
          playChord(activeFreqs, 0, 0.9);
        }
      });
    });
    const playBtn = cof.querySelector("[data-cof-play]");
    if (playBtn) playBtn.addEventListener("click", () => playChord(activeFreqs, 0, 1.0));
  }

  // 2. Scale Explorer Keyboard
  const scaleW = document.querySelector("[data-scale-widget]");
  if (scaleW) {
    const modes = {
      major: {
        baseMidi: 60,
        steps: [0, 2, 4, 5, 7, 9, 11, 12],
        tokens: ["T", "T", "S", "T", "T", "T", "S"],
        amberIdx: -1,
        note: "Major scale (C): T – T – S – T – T – T – S. Semitones sit between degrees 3–4 and 7–8.",
      },
      natural: {
        baseMidi: 57,
        steps: [0, 2, 3, 5, 7, 8, 10, 12],
        tokens: ["T", "S", "T", "T", "S", "T", "T"],
        amberIdx: -1,
        note: "Natural minor (A): follows the unaltered key signature (also descending melodic minor).",
      },
      harmonic: {
        baseMidi: 57,
        steps: [0, 2, 3, 5, 7, 8, 11, 12],
        tokens: ["T", "S", "T", "T", "S", "T+S", "S"],
        amberIdx: 5,
        note: "Harmonic minor (A): raises the 7th (G → G♯) both ways, creating a signature T+S (3-semitone) leap.",
      },
      "melodic-asc": {
        baseMidi: 57,
        steps: [0, 2, 3, 5, 7, 9, 11, 12],
        tokens: ["T", "S", "T", "T", "T", "T", "S"],
        amberIdx: -1,
        note: "Melodic minor ascending (A): raises both 6th (F♯) and 7th (G♯) to smooth out the top leap.",
      },
    };
    let currentMode = "major";
    const renderScale = (modeKey) => {
      currentMode = modeKey;
      const m = modes[modeKey];
      scaleW.querySelectorAll("[data-scale-mode]").forEach((b) => {
        b.classList.toggle("is-active", b.getAttribute("data-scale-mode") === modeKey);
      });
      const stepRow = scaleW.querySelector("[data-scale-steps]");
      stepRow.innerHTML = m.tokens
        .map((tok, i) => `<span class="step-pill${i === m.amberIdx ? " is-amber" : tok === "S" ? " is-semi" : ""}">${tok}</span>`)
        .join("");
      scaleW.querySelector("[data-scale-note]").textContent = m.note;
      scaleW.querySelectorAll("[data-kbd-key]").forEach((g) => {
        const semi = parseInt(g.getAttribute("data-kbd-key"), 10);
        const hit = m.steps.includes(semi);
        const dot = g.querySelector(".kbd-dot");
        if (dot) {
          dot.setAttribute("opacity", hit ? "1" : "0");
          dot.setAttribute("fill", semi === 11 && modeKey === "harmonic" ? "#A65F07" : "#1E4FD6");
        }
      });
    };
    scaleW.querySelectorAll("[data-scale-mode]").forEach((b) => {
      b.addEventListener("click", () => renderScale(b.getAttribute("data-scale-mode")));
    });
    const spBtn = scaleW.querySelector("[data-scale-play]");
    if (spBtn) {
      spBtn.addEventListener("click", () => {
        const m = modes[currentMode];
        m.steps.forEach((st, i) => {
          const midi = m.baseMidi + st;
          const freq = 440 * Math.pow(2, (midi - 69) / 12);
          playTone(freq, i * 0.22, 0.36, 0.14);
        });
      });
    }
    renderScale("major");
  }

  // 3. 4-Clef Pitch Alignment (rendered dynamically with abcjs)
  const clefW = document.querySelector("[data-clef-widget]");
  if (clefW) {
    let activePitch = "C4";
    let clefPollTimer = null;

    const renderClefStaves = (pitch) => {
      clefW.querySelectorAll("[data-clef-card]").forEach((card) => {
        const clefKey = card.getAttribute("data-clef-card");
        const notes = JSON.parse(card.getAttribute("data-notes-json"));
        const info = notes[pitch];
        if (!info) return;
        const descEl = card.querySelector("[data-clef-desc]");
        if (descEl) descEl.textContent = info.desc;
        const abcEl = card.querySelector("[data-clef-abc]");
        if (!abcEl || !window.ABCJS) return;
        const abc = `X:1\nL:1/1\nK:C clef=${clefKey}\n"^${pitch}"${info.abc} |]`;
        abcEl.innerHTML = "";
        window.ABCJS.renderAbc(abcEl, abc, {
          responsive: "resize",
          staffwidth: 170,
          paddingtop: 4,
          paddingbottom: 4,
          paddingleft: 4,
          paddingright: 4,
          foregroundColor: "#18181B",
        });
      });
    };

    const bootClefAbc = () => {
      if (window.ABCJS) {
        renderClefStaves(activePitch);
      } else {
        clefPollTimer = setTimeout(bootClefAbc, 60);
      }
    };

    const updateClef = (pitch, shouldPlay) => {
      activePitch = pitch;
      clefW.querySelectorAll("[data-clef-pitch]").forEach((b) => {
        b.classList.toggle("is-active", b.getAttribute("data-clef-pitch") === pitch);
      });
      renderClefStaves(pitch);
      if (!window.ABCJS && !clefPollTimer) {
        bootClefAbc();
      }
      if (shouldPlay) {
        const firstCard = clefW.querySelector("[data-clef-card]");
        if (firstCard) {
          const notes = JSON.parse(firstCard.getAttribute("data-notes-json"));
          if (notes[pitch] && notes[pitch].freq) {
            playTone(notes[pitch].freq, 0, 0.55, 0.14);
          }
        }
      }
    };

    clefW.querySelectorAll("[data-clef-pitch]").forEach((b) => {
      b.addEventListener("click", () => updateClef(b.getAttribute("data-clef-pitch"), true));
    });
    updateClef("C4", false);
    bootClefAbc();
  }

  // 4. Rhythm Pyramid UK/US Toggle & Metre Pulse Player
  const rhyW = document.querySelector("[data-rhythm-widget]");
  if (rhyW) {
    rhyW.querySelectorAll("[data-term-mode]").forEach((btn) => {
      btn.addEventListener("click", () => {
        const mode = btn.getAttribute("data-term-mode");
        rhyW.querySelectorAll("[data-term-mode]").forEach((b) => b.classList.toggle("is-active", b === btn));
        rhyW.querySelectorAll("[data-uk]").forEach((el) => {
          el.textContent = el.getAttribute(mode === "us" ? "data-us" : "data-uk");
        });
      });
    });

    const dotsWrap = rhyW.querySelector("[data-pulse-dots]");
    const descEl = rhyW.querySelector("[data-metre-desc]");
    let activeMetre = JSON.parse(rhyW.querySelector("[data-metre-btn]").getAttribute("data-metre-json"));
    let pulseTimers = [];

    const renderMetre = (m) => {
      activeMetre = m;
      descEl.textContent = m.desc;
      let html = "";
      let idx = 0;
      m.groups.forEach((size) => {
        html += `<div class="pulse-group">`;
        for (let j = 0; j < size; j++) {
          const lvl = m.pattern[idx];
          html += `<span class="pulse-dot level-${lvl}" data-pulse-idx="${idx}">${idx + 1}</span>`;
          idx += 1;
        }
        html += `</div>`;
      });
      dotsWrap.innerHTML = html;
    };

    rhyW.querySelectorAll("[data-metre-btn]").forEach((btn) => {
      btn.addEventListener("click", () => {
        pulseTimers.forEach(clearTimeout);
        pulseTimers = [];
        rhyW.querySelectorAll("[data-metre-btn]").forEach((b) => b.classList.toggle("is-active", b === btn));
        renderMetre(JSON.parse(btn.getAttribute("data-metre-json")));
      });
    });

    const playPulseBtn = rhyW.querySelector("[data-pulse-play]");
    if (playPulseBtn) {
      playPulseBtn.addEventListener("click", () => {
        pulseTimers.forEach(clearTimeout);
        pulseTimers = [];
        const stepMs = activeMetre.id === "4-4" ? 420 : 250;
        const total = activeMetre.pattern.length;
        for (let bar = 0; bar < 2; bar++) {
          activeMetre.pattern.forEach((lvl, i) => {
            const offset = (bar * total + i) * stepMs;
            playClick(lvl, offset / 1000);
            pulseTimers.push(setTimeout(() => {
              dotsWrap.querySelectorAll(".pulse-dot").forEach((d) => d.classList.remove("is-lit"));
              const el = dotsWrap.querySelector(`[data-pulse-idx="${i}"]`);
              if (el) el.classList.add("is-lit");
            }, offset));
          });
        }
        pulseTimers.push(setTimeout(() => {
          dotsWrap.querySelectorAll(".pulse-dot").forEach((d) => d.classList.remove("is-lit"));
        }, total * 2 * stepMs + 80));
      });
    }
    renderMetre(activeMetre);
  }

  // 5. 2-Octave Interval Keyboard
  const ivW = document.querySelector("[data-interval-widget]");
  if (ivW) {
    let activeSemi = 4;
    const keyCenters = { 0:18, 1:36, 2:54, 3:72, 4:90, 5:126, 6:144, 7:162, 8:180, 9:198, 10:216, 11:234, 12:270, 13:288, 14:306, 15:324, 16:342, 17:378, 18:396, 19:414, 20:432, 21:450, 22:468, 23:486, 24:522 };
    const renderIv = (iv) => {
      activeSemi = iv.semi;
      ivW.querySelector("[data-iv-title]").textContent = `${iv.name} (${iv.semi} semitones)`;
      ivW.querySelector("[data-iv-meta]").textContent = `Family: ${iv.family} • Equivalent: ${iv.compound}`;
      ivW.querySelectorAll("[data-iv-key]").forEach((g) => {
        const s = parseInt(g.getAttribute("data-iv-key"), 10);
        const dot = g.querySelector(".kbd-dot");
        const hit = s === 0 || s === iv.semi;
        if (dot) {
          dot.setAttribute("opacity", hit ? "1" : "0");
          dot.setAttribute("fill", s === 0 ? "#1E4FD6" : "#A65F07");
        }
      });
      const x2 = keyCenters[iv.semi] || 162;
      const midX = (18 + x2) / 2;
      ivW.querySelector("[data-iv-arc]").setAttribute("d", `M 18 -3 Q ${midX} ${-16 - Math.min(iv.semi, 24) * 0.65} ${x2} -3`);
    };
    ivW.querySelectorAll("[data-iv-btn]").forEach((btn) => {
      btn.addEventListener("click", () => {
        ivW.querySelectorAll("[data-iv-btn]").forEach((b) => b.classList.toggle("is-active", b === btn));
        const iv = JSON.parse(btn.getAttribute("data-iv-json"));
        renderIv(iv);
        playTone(semiToFreq(0), 0, 0.55, 0.13);
        playTone(semiToFreq(iv.semi), 0.34, 0.65, 0.13);
      });
    });
    ivW.querySelectorAll("[data-iv-play]").forEach((btn) => {
      btn.addEventListener("click", () => {
        const mode = btn.getAttribute("data-iv-play");
        if (mode === "harmonic") {
          playTone(semiToFreq(0), 0, 1.0, 0.12);
          playTone(semiToFreq(activeSemi), 0, 1.0, 0.12);
        } else {
          playTone(semiToFreq(0), 0, 0.55, 0.13);
          playTone(semiToFreq(activeSemi), 0.34, 0.65, 0.13);
        }
      });
    });
    renderIv(JSON.parse(ivW.querySelector("[data-iv-btn].is-active").getAttribute("data-iv-json")));
  }

  // 6. Cadences playback
  document.querySelectorAll("[data-cadence-play]").forEach((btn) => {
    btn.addEventListener("click", () => {
      const chords = JSON.parse(btn.getAttribute("data-chords-json"));
      chords.forEach((ch, idx) => {
        playChord(ch, idx * 0.62, idx === chords.length - 1 ? 1.15 : 0.6);
      });
    });
  });

  // 7. Transposition visual widget
  const transW = document.querySelector("[data-trans-widget]");
  if (transW) {
    const pitchMap = { C: 0, "C♯": 1, "D♭": 1, D: 2, "E♭": 3, E: 4, F: 5, "F♯": 6, G: 7, "A♭": 8, A: 9, "B♭": 10, B: 11 };
    const names = ["C", "C♯", "D", "E♭", "E", "F", "F♯", "G", "A♭", "A", "B♭", "B"];
    const dirSel = transW.querySelector("[data-tw-dir]");
    const noteSel = transW.querySelector("[data-tw-note]");
    const updateTw = () => {
      const dir = dirSel.value;
      const n = noteSel.value;
      const base = pitchMap[n];
      transW.querySelectorAll("[data-tw-card]").forEach((card) => {
        const semi = parseInt(card.getAttribute("data-semi"), 10);
        const out = dir === "to-sounding" ? names[(base - semi + 12) % 12] : names[(base + semi) % 12];
        card.querySelector("[data-tw-from-lbl]").textContent = dir === "to-sounding" ? "Written" : "Sounding";
        card.querySelector("[data-tw-to-lbl]").textContent = dir === "to-sounding" ? "Sounding" : "Written";
        card.querySelector("[data-tw-from]").textContent = n;
        card.querySelector("[data-tw-to]").textContent = out;
      });
    };
    dirSel.addEventListener("change", updateTw);
    noteSel.addEventListener("change", updateTw);
  }

  // 8. Ornaments playback
  document.querySelectorAll("[data-orn-play]").forEach((btn) => {
    btn.addEventListener("click", () => {
      const notes = JSON.parse(btn.getAttribute("data-notes-json"));
      const stepMs = parseInt(btn.getAttribute("data-step-ms") || "100", 10);
      notes.forEach((f, idx) => {
        playTone(f, (idx * stepMs) / 1000, idx === notes.length - 1 ? 0.65 : stepMs / 1000 + 0.06, 0.14);
      });
    });
  });

  // 9. Orchestra seating map
  const orchW = document.querySelector("[data-orch-widget]");
  if (orchW) {
    const panel = orchW.querySelector("[data-orch-panel]");
    const families = JSON.parse(panel.getAttribute("data-families-json"));
    const byKey = {};
    families.forEach((f) => (byKey[f.key] = f));
    const selectZone = (key) => {
      const f = byKey[key];
      if (!f) return;
      orchW.querySelectorAll("[data-orch-zone]").forEach((z) => z.classList.toggle("is-active", z.getAttribute("data-orch-zone") === key));
      orchW.querySelector("[data-orch-badge]").textContent = f.label;
      orchW.querySelector("[data-orch-sound]").textContent = f.sound;
      orchW.querySelector("[data-orch-members]").textContent = f.members;
    };
    orchW.querySelectorAll("[data-orch-zone]").forEach((z) => {
      z.addEventListener("click", () => selectZone(z.getAttribute("data-orch-zone")));
      z.addEventListener("keydown", (e) => {
        if (e.key === "Enter" || e.key === " ") {
          e.preventDefault();
          selectZone(z.getAttribute("data-orch-zone"));
        }
      });
    });
  }

  // 10. Reference Topic 3-Question Mini-Quiz
  document.querySelectorAll("[data-ref-quiz]").forEach((quiz) => {
    const total = parseInt(quiz.getAttribute("data-total") || "3", 10);
    const scoreEl = quiz.querySelector("[data-rq-score]");
    const answered = new Set();
    let score = 0;
    quiz.querySelectorAll("[data-rq-q]").forEach((qBlock) => {
      const qid = qBlock.getAttribute("data-rq-q");
      const fb = qBlock.querySelector("[data-rq-feedback]");
      qBlock.querySelectorAll("[data-rq-choice]").forEach((btn) => {
        btn.addEventListener("click", () => {
          if (answered.has(qid)) return;
          answered.add(qid);
          const ok = btn.getAttribute("data-correct") === "true";
          if (ok) {
            score += 1;
            btn.classList.add("correct");
            fb.className = "hint-box success";
            fb.textContent = "Correct — " + btn.getAttribute("data-explain");
          } else {
            btn.classList.add("wrong");
            fb.className = "hint-box";
            fb.textContent = "Guided Hint: " + btn.getAttribute("data-explain");
          }
          fb.hidden = false;
          if (scoreEl) scoreEl.textContent = `Score: ${score} / ${total}`;
        });
      });
    });
  });

  // 11. Terms Flashcard Study Mode (synced with active table filters)
  const fcToggle = document.querySelector("[data-view-toggle]");
  const fcStage = document.querySelector("[data-flashcard-stage]");
  const dictTableWrap = document.querySelector("[data-dict-table-wrap]");
  if (fcToggle && fcStage && dictTableWrap) {
    let deck = [];
    let idx = 0;
    let flipped = false;

    const getVisibleDeck = () => {
      const rows = [...document.querySelectorAll("[data-glossary-row]")].filter((r) => r.style.display !== "none");
      return rows.map((r) => {
        if (r.hasAttribute("data-term")) {
          return {
            term: r.getAttribute("data-term") || "",
            label: r.getAttribute("data-label") || "",
            grade: `G${r.getAttribute("data-grade") || ""}`,
            meaning: r.getAttribute("data-meaning") || "",
          };
        }
        const tds = r.querySelectorAll("td");
        return {
          term: tds[0]?.textContent?.trim() || "",
          label: tds[1]?.textContent?.trim() || "",
          grade: tds[2]?.textContent?.trim() || "",
          meaning: tds[3]?.textContent?.trim() || "",
        };
      });
    };

    const renderCard = () => {
      const cardEl = fcStage.querySelector("[data-fc-card]");
      const countEl = fcStage.querySelector("[data-fc-counter]");
      if (!deck.length) {
        fcStage.querySelector("[data-fc-term]").textContent = "No terms match your current filters.";
        fcStage.querySelector("[data-fc-meta]").textContent = "";
        fcStage.querySelector("[data-fc-meaning]").textContent = "Try resetting your search or grade filter.";
        countEl.textContent = "0 / 0";
        return;
      }
      if (idx >= deck.length) idx = 0;
      if (idx < 0) idx = deck.length - 1;
      const item = deck[idx];
      fcStage.querySelector("[data-fc-term]").textContent = item.term;
      fcStage.querySelector("[data-fc-meta]").textContent = `${item.label} • ${item.grade}`;
      fcStage.querySelector("[data-fc-meaning]").textContent = item.meaning;
      countEl.textContent = `${idx + 1} / ${deck.length}`;
      cardEl.classList.toggle("is-flipped", flipped);
    };

    const syncDeck = () => {
      deck = getVisibleDeck();
      idx = 0;
      flipped = false;
      renderCard();
    };

    fcToggle.querySelectorAll("[data-view-mode]").forEach((btn) => {
      btn.addEventListener("click", () => {
        const mode = btn.getAttribute("data-view-mode");
        fcToggle.querySelectorAll("[data-view-mode]").forEach((b) => b.classList.toggle("is-active", b === btn));
        if (mode === "cards") {
          dictTableWrap.hidden = true;
          fcStage.hidden = false;
          syncDeck();
        } else {
          fcStage.hidden = true;
          dictTableWrap.hidden = false;
        }
      });
    });

    fcStage.querySelector("[data-fc-card]").addEventListener("click", () => {
      flipped = !flipped;
      fcStage.querySelector("[data-fc-card]").classList.toggle("is-flipped", flipped);
    });
    fcStage.querySelector("[data-fc-prev]").addEventListener("click", () => { idx -= 1; flipped = false; renderCard(); });
    fcStage.querySelector("[data-fc-next]").addEventListener("click", () => { idx += 1; flipped = false; renderCard(); });
    fcStage.querySelector("[data-fc-shuffle]").addEventListener("click", () => {
      for (let i = deck.length - 1; i > 0; i--) {
        const j = Math.floor(Math.random() * (i + 1));
        const tmp = deck[i]; deck[i] = deck[j]; deck[j] = tmp;
      }
      idx = 0; flipped = false; renderCard();
    });

    // Re-sync deck whenever category/grade filter buttons or search input change
    document.querySelectorAll("[data-glossary-filters] button, [data-glossary-grade-filters] button").forEach((b) => {
      b.addEventListener("click", () => setTimeout(() => { if (!fcStage.hidden) syncDeck(); }, 0));
    });
    const gs = document.querySelector("[data-glossary-search]");
    if (gs) gs.addEventListener("input", () => { if (!fcStage.hidden) syncDeck(); });
  }
})();
