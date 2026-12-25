(function () {
  // Mobile nav toggle
  const toggle = document.querySelector("[data-nav-toggle]");
  const nav = document.querySelector("[data-nav-links]");
  if (toggle && nav) {
    toggle.addEventListener("click", () => {
      nav.classList.toggle("open");
    });
  }

  // Interactive Grade 5 Demo on Homepage (powered by abcjs real engraving + rotating question bank)
  const abcDemo = document.querySelector("[data-abc-demo]");
  const demoStaveEl = document.getElementById("demo-stave");
  if (abcDemo && demoStaveEl) {
    const questions = [
      {
        meta: "Section 2 • Transposition",
        question: "In a part written for Clarinet in B♭, what pitch sounds when the player reads written C5?",
        staveLabel: "Clarinet in B♭ (written)",
        abc: "X:1\nM:4/4\nL:1/2\nK:C\nc2 |]",
        choices: [
          { label: "B♭4 (a major 2nd lower)", correct: true, success: "<strong>Correct: B♭4 (a major 2nd lower).</strong> Clarinet in B♭ sounds a major 2nd lower than written—so written C5 sounds B♭4." },
          { label: "D5 (a major 2nd higher)", correct: false, hint: "Clarinet in B♭ sounds LOWER than written—when it reads written C, it sounds concert B♭." },
          { label: "C5 (concert pitch)", correct: false, hint: "Only non-transposing instruments like flute or oboe sound at concert pitch." }
        ]
      },
      {
        meta: "Section 3 • Key Signatures",
        question: "Which major key—and its relative minor—uses this key signature of four flats?",
        staveLabel: "4 Flats (B♭, E♭, A♭, D♭)",
        abc: "X:1\nM:4/4\nL:1/2\nK:Ab\nA2 c2 |]",
        choices: [
          { label: "A♭ major / F minor", correct: true, success: "<strong>Correct: A♭ major / F minor.</strong> Look at the penultimate flat (A♭) to find the major key, then count down 3 semitones to F minor." },
          { label: "E♭ major / C minor", correct: false, hint: "E♭ major only has 3 flats (B♭, E♭, A♭). Here there are 4 flats." },
          { label: "D♭ major / B♭ minor", correct: false, hint: "D♭ major has 5 flats. The second-to-last flat here is A♭." }
        ]
      },
      {
        meta: "Section 2 • Alto Clef",
        question: "In alto clef (used by the viola), what note is shown on the third line?",
        staveLabel: "Alto Clef (C Clef)",
        abc: "X:1\nM:4/4\nL:1/2\nK:C clef=alto\nC2 |]",
        choices: [
          { label: "Middle C (C4)", correct: true, success: "<strong>Correct: Middle C (C4).</strong> The centre of the alto clef points directly to the middle line, which is Middle C." },
          { label: "B4 (as in treble clef)", correct: false, hint: "In alto clef, the middle line is NOT B4—the clef's centre marks Middle C." },
          { label: "D3 (as in bass clef)", correct: false, hint: "The alto C clef centres on Middle C (C4), not bass clef D3." }
        ]
      },
      {
        meta: "Section 4 • Intervals",
        question: "What is the exact interval from C4 up to A♭4?",
        staveLabel: "Harmonic Interval",
        abc: "X:1\nM:4/4\nL:1/1\nK:C\n[C_A] |]",
        choices: [
          { label: "Minor 6th", correct: true, success: "<strong>Correct: Minor 6th.</strong> C to A♮ is a major 6th; lowering the upper note by a semitone to A♭ makes it a minor 6th." },
          { label: "Major 6th", correct: false, hint: "In C major, the 6th degree is A♮. Because this note is A♭, it is one semitone smaller." },
          { label: "Augmented 5th", correct: false, hint: "Count the letter names C-D-E-F-G-A: that's 6 letters, so it must be a type of 6th." }
        ]
      },
      {
        meta: "Section 1 • Irregular Time",
        question: "What is the time-signature category of this 5/4 bar?",
        staveLabel: "Irregular Time Signature",
        abc: "X:1\nM:5/4\nL:1/4\nK:C\nC D E F G |]",
        choices: [
          { label: "Simple quintuple time", correct: true, success: "<strong>Correct: Simple quintuple time.</strong> 5/4 has five undotted crotchet (quarter-note) beats per bar—making it quintuple simple time." },
          { label: "Compound duple time", correct: false, hint: "Compound duple time (like 6/8) has two dotted beats per bar, not five." },
          { label: "Simple quadruple time", correct: false, hint: "Quadruple time (like 4/4) has four beats per bar—count the five crotchets here." }
        ]
      }
    ];

    let currentIdx = Math.floor(Math.random() * questions.length);
    const metaEl = abcDemo.querySelector("[data-demo-meta]");
    const qEl = abcDemo.querySelector("[data-demo-question]");
    const staveLabelEl = abcDemo.querySelector("[data-demo-stave-label]");
    const choicesWrap = abcDemo.querySelector("[data-demo-choices]");
    const feedbackEl = abcDemo.querySelector("[data-demo-feedback]");
    const nextBtn = abcDemo.querySelector("[data-demo-next]");

    const renderQuestion = (idx) => {
      const q = questions[idx];
      if (metaEl) metaEl.textContent = q.meta;
      if (qEl) qEl.textContent = q.question;
      if (staveLabelEl) staveLabelEl.textContent = q.staveLabel;
      if (feedbackEl) {
        feedbackEl.hidden = true;
        feedbackEl.innerHTML = "";
      }

      if (choicesWrap) {
        choicesWrap.innerHTML = "";
        q.choices.forEach((choice) => {
          const btn = document.createElement("button");
          btn.type = "button";
          btn.className = "choice-btn";
          btn.textContent = choice.label;
          btn.addEventListener("click", () => {
            choicesWrap.querySelectorAll("button").forEach((b) => b.classList.remove("correct", "wrong"));
            if (choice.correct) {
              btn.classList.add("correct");
              feedbackEl.className = "hint-box success";
              feedbackEl.innerHTML = choice.success;
            } else {
              btn.classList.add("wrong");
              feedbackEl.className = "hint-box";
              feedbackEl.innerHTML = "<strong>Guided Hint:</strong> " + choice.hint;
            }
            feedbackEl.hidden = false;
          });
          choicesWrap.appendChild(btn);
        });
      }

      if (window.ABCJS) {
        demoStaveEl.innerHTML = "";
        window.ABCJS.renderAbc("demo-stave", q.abc, {
          responsive: "resize",
          staffwidth: 320,
          paddingtop: 6,
          paddingbottom: 6,
          paddingleft: 4,
          paddingright: 4,
          foregroundColor: "#18181B"
        });
      }
    };

    const bootAbc = () => {
      if (window.ABCJS) {
        renderQuestion(currentIdx);
      } else {
        setTimeout(bootAbc, 50);
      }
    };
    bootAbc();

    if (nextBtn) {
      nextBtn.addEventListener("click", () => {
        currentIdx = (currentIdx + 1) % questions.length;
        renderQuestion(currentIdx);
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
      const total = pPts + tPts;

      document.getElementById("ucas-practical-pts").textContent = pPts;
      document.getElementById("ucas-theory-pts").textContent = tPts;
      document.getElementById("ucas-total-pts").textContent = total;
    };

    ucasForm.addEventListener("change", updateUCAS);
    updateUCAS();
  }

  // Key Signature & Relative Minor Finder
  const keysigSelect = document.getElementById("keysig-select");
  if (keysigSelect) {
    const keyData = {
      "0":  { major: "C Major",  minor: "A Minor",   acc: "None (0 sharps, 0 flats)", tip: "In A harmonic minor, raise the 7th degree (G → G♯) with an accidental." },
      "1s": { major: "G Major",  minor: "E Minor",   acc: "F♯ (1 sharp)", tip: "In E harmonic minor, raise the 7th degree (D → D♯) with an accidental." },
      "2s": { major: "D Major",  minor: "B Minor",   acc: "F♯, C♯ (2 sharps)", tip: "In B harmonic minor, raise the 7th degree (A → A♯) with an accidental." },
      "3s": { major: "A Major",  minor: "F♯ Minor",  acc: "F♯, C♯, G♯ (3 sharps)", tip: "In F♯ harmonic minor, raise the 7th degree (E → E♯) with an accidental." },
      "4s": { major: "E Major",  minor: "C♯ Minor",  acc: "F♯, C♯, G♯, D♯ (4 sharps)", tip: "In C♯ harmonic minor, raise the 7th degree (B → B♯) with an accidental." },
      "5s": { major: "B Major",  minor: "G♯ Minor",  acc: "F♯, C♯, G♯, D♯, A♯ (5 sharps)", tip: "In G♯ harmonic minor, raise the 7th degree (F♯ → F𝄪 double sharp) with an accidental." },
      "6s": { major: "F♯ Major", minor: "D♯ Minor",  acc: "F♯, C♯, G♯, D♯, A♯, E♯ (6 sharps)", tip: "In D♯ harmonic minor, raise the 7th degree (C♯ → C𝄪 double sharp) with an accidental." },
      "1f": { major: "F Major",  minor: "D Minor",   acc: "B♭ (1 flat)", tip: "In D harmonic minor, raise the 7th degree (C → C♯) with an accidental." },
      "2f": { major: "B♭ Major", minor: "G Minor",   acc: "B♭, E♭ (2 flats)", tip: "In G harmonic minor, raise the 7th degree (F → F♯) with an accidental." },
      "3f": { major: "E♭ Major", minor: "C Minor",   acc: "B♭, E♭, A♭ (3 flats)", tip: "In C harmonic minor, raise the 7th degree (B♭ → B♮) with an accidental." },
      "4f": { major: "A♭ Major", minor: "F Minor",   acc: "B♭, E♭, A♭, D♭ (4 flats)", tip: "In F harmonic minor, raise the 7th degree (E♭ → E♮) with an accidental." },
      "5f": { major: "D♭ Major", minor: "B♭ Minor",  acc: "B♭, E♭, A♭, D♭, G♭ (5 flats)", tip: "In B♭ harmonic minor, raise the 7th degree (A♭ → A♮) with an accidental." },
      "6f": { major: "G♭ Major", minor: "E♭ Minor",  acc: "B♭, E♭, A♭, D♭, G♭, C♭ (6 flats)", tip: "In E♭ harmonic minor, raise the 7th degree (D♭ → D♮) with an accidental." },
    };

    const updateKeySig = () => {
      const d = keyData[keysigSelect.value];
      if (!d) return;
      document.getElementById("ks-major").textContent = d.major;
      document.getElementById("ks-minor").textContent = d.minor;
      document.getElementById("ks-accidentals").textContent = d.acc;
      document.getElementById("ks-tip").textContent = d.tip;
    };
    keysigSelect.addEventListener("change", updateKeySig);
    updateKeySig();
  }

  // Transposing Instruments Calculator
  const trTool = document.querySelector("[data-transpose-tool]");
  if (trTool) {
    const pitchMap = { "C": 0, "C#": 1, "Db": 1, "D": 2, "Eb": 3, "E": 4, "F": 5, "F#": 6, "G": 7, "Ab": 8, "A": 9, "Bb": 10, "B": 11 };
    const sharpNames = ["C", "C♯", "D", "E♭", "E", "F", "F♯", "G", "A♭", "A", "B♭", "B"];
    const displayNote = (n) => n.replace("#", "♯").replace("b", "♭");
    const instRules = {
      bb: { name: "Clarinet / Trumpet in B♭", interval: "major 2nd", semitones: 2 },
      a:  { name: "Clarinet in A", interval: "minor 3rd", semitones: 3 },
      f:  { name: "French Horn / Cor Anglais in F", interval: "perfect 5th", semitones: 7 },
      eb: { name: "Alto Saxophone in E♭", interval: "major 6th", semitones: 9 },
    };

    const updateTranspose = () => {
      const instKey = document.getElementById("tr-instrument").value;
      const dir = document.getElementById("tr-direction").value;
      const note = document.getElementById("tr-note").value;
      const rule = instRules[instKey];
      const base = pitchMap[note];
      const shifted = dir === "to-sounding"
        ? (base - rule.semitones + 12) % 12
        : (base + rule.semitones) % 12;
      const outNote = sharpNames[shifted];

      document.getElementById("tr-result").textContent = outNote;
      const exp = document.getElementById("tr-explanation");
      if (dir === "to-sounding") {
        exp.innerHTML = `${rule.name} sounds a <strong>${rule.interval} lower</strong> than written. Written <strong>${displayNote(note)}</strong> sounds concert <strong>${outNote}</strong>.`;
      } else {
        exp.innerHTML = `To sound concert <strong>${displayNote(note)}</strong> on ${rule.name}, write a <strong>${rule.interval} higher</strong>: <strong>${outNote}</strong>.`;
      }
    };

    trTool.addEventListener("change", updateTranspose);
    updateTranspose();
  }

  // UK/US Note-Value & Italian Terms Glossary Filter + Category Pills
  const glossarySearch = document.querySelector("[data-glossary-search]");
  const glossaryRows = document.querySelectorAll("[data-glossary-row]");
  const glossaryFilterWrap = document.querySelector("[data-glossary-filters]");
  let activeGlossaryCat = "all";

  const applyGlossaryFilter = () => {
    const q = glossarySearch ? glossarySearch.value.trim().toLowerCase() : "";
    glossaryRows.forEach((row) => {
      const cat = row.getAttribute("data-cat");
      const matchesCat = activeGlossaryCat === "all" || cat === activeGlossaryCat;
      const matchesText = row.textContent.toLowerCase().includes(q);
      row.style.display = matchesCat && matchesText ? "" : "none";
    });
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

  if (glossarySearch && glossaryRows.length) {
    glossarySearch.addEventListener("input", applyGlossaryFilter);
  }

  // 5-Question Grade 5 Readiness Check (grade-5-guide.html)
  const quizContainer = document.querySelector("[data-readiness-quiz]");
  if (quizContainer) {
    const scoreEl = document.getElementById("quiz-score");
    const answered = new Set();
    let correctCount = 0;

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
            fb.textContent = "Correct — " + btn.getAttribute("data-q-explain");
          } else {
            btn.classList.add("wrong");
            fb.className = "hint-box";
            fb.textContent = "Check this: " + btn.getAttribute("data-q-explain");
          }
          fb.hidden = false;
          if (scoreEl) {
            scoreEl.textContent = `${correctCount} / 5 (${answered.size} answered)`;
          }
        });
      });
    });
  }
})();
