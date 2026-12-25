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

  // Interactive Demo on Homepage (powered by abcjs real engraving + localized rotating question bank)
  const abcDemo = document.querySelector("[data-abc-demo]");
  const demoStaveEl = document.getElementById("demo-stave");
  if (abcDemo && demoStaveEl) {
    const hintPrefixByLang = {
      en: "<strong>Guided Hint:</strong> ",
      fr: "<strong>Indice guidé :</strong> ",
      de: "<strong>Geführter Hinweis:</strong> ",
      es: "<strong>Pista guiada:</strong> ",
      ja: "<strong>ガイドヒント：</strong> ",
    };

    const questionsByLang = {
      en: [
        {
          meta: "Section 2 • Transposition",
          question: "In a part written for Clarinet in B♭, what pitch sounds when the player reads written C5?",
          staveLabel: "Clarinet in B♭ (written)",
          abc: "X:1\nM:4/4\nL:1/2\nK:C\nc2 |]",
          choices: [
            { label: "B♭4 (a major 2nd lower)", correct: true, success: "<strong>Correct: B♭4 (a major 2nd lower).</strong> Clarinet in B♭ sounds a major 2nd lower than written—so written C5 sounds B♭4." },
            { label: "D5 (a major 2nd higher)", correct: false, hint: "Clarinet in B♭ sounds LOWER than written—when it reads written C, it sounds concert B♭." },
            { label: "C5 (concert pitch)", correct: false, hint: "Only non-transposing instruments like flute or oboe sound at concert pitch." },
          ],
        },
        {
          meta: "Section 3 • Key Signatures",
          question: "Which major key—and its relative minor—uses this key signature of four flats?",
          staveLabel: "4 Flats (B♭, E♭, A♭, D♭)",
          abc: "X:1\nM:4/4\nL:1/2\nK:Ab\nA2 c2 |]",
          choices: [
            { label: "A♭ major / F minor", correct: true, success: "<strong>Correct: A♭ major / F minor.</strong> Look at the penultimate flat (A♭) to find the major key, then count down 3 semitones to F minor." },
            { label: "E♭ major / C minor", correct: false, hint: "E♭ major only has 3 flats (B♭, E♭, A♭). Here there are 4 flats." },
            { label: "D♭ major / B♭ minor", correct: false, hint: "D♭ major has 5 flats. The second-to-last flat here is A♭." },
          ],
        },
        {
          meta: "Section 2 • Alto Clef",
          question: "In alto clef (used by the viola), what note is shown on the third line?",
          staveLabel: "Alto Clef (C Clef)",
          abc: "X:1\nM:4/4\nL:1/2\nK:C clef=alto\nC2 |]",
          choices: [
            { label: "Middle C (C4)", correct: true, success: "<strong>Correct: Middle C (C4).</strong> The centre of the alto clef points directly to the middle line, which is Middle C." },
            { label: "B4 (as in treble clef)", correct: false, hint: "In alto clef, the middle line is NOT B4—the clef's centre marks Middle C." },
            { label: "D3 (as in bass clef)", correct: false, hint: "The alto C clef centres on Middle C (C4), not bass clef D3." },
          ],
        },
        {
          meta: "Section 4 • Intervals",
          question: "What is the exact interval from C4 up to A♭4?",
          staveLabel: "Harmonic Interval",
          abc: "X:1\nM:4/4\nL:1/1\nK:C\n[C_A] |]",
          choices: [
            { label: "Minor 6th", correct: true, success: "<strong>Correct: Minor 6th.</strong> C to A♮ is a major 6th; lowering the upper note by a semitone to A♭ makes it a minor 6th." },
            { label: "Major 6th", correct: false, hint: "In C major, the 6th degree is A♮. Because this note is A♭, it is one semitone smaller." },
            { label: "Augmented 5th", correct: false, hint: "Count the letter names C-D-E-F-G-A: that's 6 letters, so it must be a type of 6th." },
          ],
        },
        {
          meta: "Section 1 • Irregular Time",
          question: "What is the time-signature category of this 5/4 bar?",
          staveLabel: "Irregular Time Signature",
          abc: "X:1\nM:5/4\nL:1/4\nK:C\nC D E F G |]",
          choices: [
            { label: "Simple quintuple time", correct: true, success: "<strong>Correct: Simple quintuple time.</strong> 5/4 has five undotted crotchet (quarter-note) beats per bar—making it quintuple simple time." },
            { label: "Compound duple time", correct: false, hint: "Compound duple time (like 6/8) has two dotted beats per bar, not five." },
            { label: "Simple quadruple time", correct: false, hint: "Quadruple time (like 4/4) has four beats per bar—count the five crotchets here." },
          ],
        },
      ],
      fr: [
        {
          meta: "Section 2 • Transposition",
          question: "Pour une clarinette en Si♭, quelle note réelle sonne lorsque l'instrumentiste lit un Do5 écrit ?",
          staveLabel: "Clarinette en Si♭ (écrit)",
          abc: "X:1\nM:4/4\nL:1/2\nK:C\nc2 |]",
          choices: [
            { label: "Si♭4 (une seconde majeure plus bas)", correct: true, success: "<strong>Exact : Si♭4 (une seconde majeure plus bas).</strong> La clarinette en Si♭ sonne une seconde majeure plus bas que l'écrit." },
            { label: "Ré5 (une seconde majeure plus haut)", correct: false, hint: "La clarinette en Si♭ sonne PLUS BAS que l'écrit : un Do écrit sonne Si♭." },
            { label: "Do5 (hauteur réelle)", correct: false, hint: "Seuls les instruments non transpositeurs (flûte, hautbois) sonnent en Do." },
          ],
        },
        {
          meta: "Section 3 • Armures",
          question: "Quelle tonalité majeure — et sa relative mineure — possède quatre bémols à l'armure ?",
          staveLabel: "4 bémols (Si♭, Mi♭, La♭, Ré♭)",
          abc: "X:1\nM:4/4\nL:1/2\nK:Ab\nA2 c2 |]",
          choices: [
            { label: "La♭ majeur / Fa mineur", correct: true, success: "<strong>Exact : La♭ majeur / Fa mineur.</strong> L'avant-dernier bémol (La♭) donne le majeur, et on descend d'une tierce mineure vers Fa mineur." },
            { label: "Mi♭ majeur / Do mineur", correct: false, hint: "Mi♭ majeur n'a que 3 bémols. Ici, il y en a 4." },
            { label: "Ré♭ majeur / Si♭ mineur", correct: false, hint: "Ré♭ majeur a 5 bémols. L'avant-dernier bémol ici est La♭." },
          ],
        },
        {
          meta: "Section 2 • Clé d'Ut 3",
          question: "En clé d'Ut 3 (utilisée par l'alto), quelle note se trouve sur la 3e ligne ?",
          staveLabel: "Clé d'Ut 3 (Alto)",
          abc: "X:1\nM:4/4\nL:1/2\nK:C clef=alto\nC2 |]",
          choices: [
            { label: "Do central (Do3 / C4)", correct: true, success: "<strong>Exact : Do central (C4).</strong> Le centre de la clé d'Ut 3 désigne directement la 3e ligne." },
            { label: "Si (comme en clé de Sol)", correct: false, hint: "En clé d'Ut 3, la 3e ligne n'est pas Si : le centre de la clé indique Do4." },
            { label: "Ré (comme en clé de Fa)", correct: false, hint: "La clé d'Ut 3 est centrée sur le Do4, pas sur le Ré3." },
          ],
        },
      ],
      de: [
        {
          meta: "Bereich 2 • Transposition",
          question: "Welcher Ton klingt bei einer B-Klarinette, wenn ein notiertes c'' (C5) gelesen wird?",
          staveLabel: "Klarinette in B (notiert)",
          abc: "X:1\nM:4/4\nL:1/2\nK:C\nc2 |]",
          choices: [
            { label: "B4 (eine große Sekunde tiefer)", correct: true, success: "<strong>Richtig: B4 (eine große Sekunde tiefer).</strong> Die B-Klarinette klingt eine große Sekunde tiefer als notiert." },
            { label: "D5 (eine große Sekunde höher)", correct: false, hint: "Die B-Klarinette klingt TIEFER als notiert — ein geschriebenes C klingt als B." },
            { label: "C5 (Klingend)", correct: false, hint: "Nur nicht-transponierende Instrumente wie Flöte oder Oboe klingen wie notiert." },
          ],
        },
        {
          meta: "Bereich 3 • Tonarten",
          question: "Welche Dur-Tonart — und ihre Parallel-Molltonart — hat vier b-Vorzeichen?",
          staveLabel: "4 b (B, Es, As, Des)",
          abc: "X:1\nM:4/4\nL:1/2\nK:Ab\nA2 c2 |]",
          choices: [
            { label: "As-Dur / f-Moll", correct: true, success: "<strong>Richtig: As-Dur / f-Moll.</strong> Das vorletzte b (As) nennt die Dur-Tonart, eine kleine Terz tiefer liegt f-Moll." },
            { label: "Es-Dur / c-Moll", correct: false, hint: "Es-Dur hat nur 3 b-Vorzeichen. Hier stehen 4 b." },
            { label: "Des-Dur / b-Moll", correct: false, hint: "Des-Dur hat 5 b-Vorzeichen. Das vorletzte b ist hier As." },
          ],
        },
        {
          meta: "Bereich 2 • Altschlüssel",
          question: "Welcher Ton liegt im Altschlüssel (Bratsche) auf der dritten Linie?",
          staveLabel: "Altschlüssel (C-Schlüssel)",
          abc: "X:1\nM:4/4\nL:1/2\nK:C clef=alto\nC2 |]",
          choices: [
            { label: "Eingestrichenes C (C4)", correct: true, success: "<strong>Richtig: Eingestrichenes C (C4).</strong> Die Mitte des Altschlüssels zeigt direkt auf C4." },
            { label: "H4 (wie im Violinschlüssel)", correct: false, hint: "Im Altschlüssel liegt auf der Mittellinie das C4, nicht H4." },
            { label: "D3 (wie im Bassschlüssel)", correct: false, hint: "Der Altschlüssel markiert C4 auf der mittleren Linie." },
          ],
        },
      ],
      es: [
        {
          meta: "Sección 2 • Transposición",
          question: "En una parte para Clarinete en Si♭, ¿qué nota suena realmente cuando el músico lee Do5?",
          staveLabel: "Clarinete en Si♭ (escrito)",
          abc: "X:1\nM:4/4\nL:1/2\nK:C\nc2 |]",
          choices: [
            { label: "Si♭4 (una 2.ª mayor más grave)", correct: true, success: "<strong>Correcto: Si♭4 (una 2.ª mayor más grave).</strong> El clarinete en Si♭ suena una segunda mayor por debajo de lo escrito." },
            { label: "Re5 (una 2.ª mayor más aguda)", correct: false, hint: "El clarinete en Si♭ suena MÁS GRAVE que lo escrito: Do escrito suena Si♭." },
            { label: "Do5 (sonido real)", correct: false, hint: "Solo los instrumentos no transpositores como flauta u oboe suenan en Do." },
          ],
        },
        {
          meta: "Sección 3 • Armaduras",
          question: "¿Qué tonalidad mayor —y su relativa menor— utiliza esta armadura de cuatro bemoles?",
          staveLabel: "4 bemoles (Si♭, Mi♭, La♭, Re♭)",
          abc: "X:1\nM:4/4\nL:1/2\nK:Ab\nA2 c2 |]",
          choices: [
            { label: "La♭ mayor / Fa menor", correct: true, success: "<strong>Correcto: La♭ mayor / Fa menor.</strong> El penúltimo bemol (La♭) indica la tonalidad mayor; baja 3 semitonos para Fa menor." },
            { label: "Mi♭ mayor / Do menor", correct: false, hint: "Mi♭ mayor solo tiene 3 bemoles. Aquí hay 4." },
            { label: "Re♭ mayor / Si♭ menor", correct: false, hint: "Re♭ mayor tiene 5 bemoles. El penúltimo bemol aquí es La♭." },
          ],
        },
        {
          meta: "Sección 2 • Clave de Do en 3.ª",
          question: "En clave de Do en 3.ª (usada por la viola), ¿qué nota está en la tercera línea?",
          staveLabel: "Clave de Do en 3.ª",
          abc: "X:1\nM:4/4\nL:1/2\nK:C clef=alto\nC2 |]",
          choices: [
            { label: "Do central (C4)", correct: true, success: "<strong>Correcto: Do central (C4).</strong> El centro de la clave señala directamente la tercera línea." },
            { label: "Si4 (como en clave de Sol)", correct: false, hint: "En clave de Do en 3.ª la línea central es Do4, no Si4." },
            { label: "Re3 (como en clave de Fa)", correct: false, hint: "La clave de Do en 3.ª fija el Do central en la tercera línea." },
          ],
        },
      ],
      ja: [
        {
          meta: "セクション2 • 移調楽器",
          question: "B♭クラリネットの楽譜で記譜上のC5（ド）を吹くと、実際にはどの音（実音）が鳴りますか？",
          staveLabel: "B♭クラリネット（記譜音）",
          abc: "X:1\nM:4/4\nL:1/2\nK:C\nc2 |]",
          choices: [
            { label: "B♭4（長2度下）", correct: true, success: "<strong>正解：B♭4（長2度下）。</strong> B♭クラリネットは記譜より長2度低く鳴るため、記譜のC5は実音B♭4になります。" },
            { label: "D5（長2度上）", correct: false, hint: "B♭クラリネットは記譜より「低く」鳴ります。記譜のCは実音B♭です。" },
            { label: "C5（実音と同じ）", correct: false, hint: "フルートやオーボエなどの非移調楽器のみ記譜通りに鳴ります。" },
          ],
        },
        {
          meta: "セクション3 • 調号",
          question: "フラット4つの調号を使う長調（および平行調の短調）はどれですか？",
          staveLabel: "フラット4つ（B♭, E♭, A♭, D♭）",
          abc: "X:1\nM:4/4\nL:1/2\nK:Ab\nA2 c2 |]",
          choices: [
            { label: "変イ長調（A♭ major）／ヘ短調（F minor）", correct: true, success: "<strong>正解：変イ長調 / ヘ短調。</strong> 最後から2番目のフラット（A♭）が長調の主音です。" },
            { label: "変ホ長調（E♭ major）／ハ短調（C minor）", correct: false, hint: "変ホ長調のフラットは3つです。ここでは4つ付いています。" },
            { label: "変ニ長調（D♭ major）／変ロ短調（B♭ minor）", correct: false, hint: "変ニ長調はフラット5つです。" },
          ],
        },
        {
          meta: "セクション2 • アルト記号",
          question: "アルト記号（ヴィオラなどで使用）の真ん中（第3線）の音は何ですか？",
          staveLabel: "アルト記号（ハ音記号）",
          abc: "X:1\nM:4/4\nL:1/2\nK:C clef=alto\nC2 |]",
          choices: [
            { label: "中央ハ（C4）", correct: true, success: "<strong>正解：中央ハ（C4）。</strong> アルト記号の中心が指す第3線が中央のド（C4）です。" },
            { label: "B4（ト音記号と同じ）", correct: false, hint: "アルト記号の第3線はB4ではなく中央ハ（C4）です。" },
            { label: "D3（ヘ音記号と同じ）", correct: false, hint: "アルト記号の中心はC4を示します。" },
          ],
        },
      ],
    };

    const questions = questionsByLang[lang] || questionsByLang.en;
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
              feedbackEl.innerHTML = (hintPrefixByLang[lang] || hintPrefixByLang.en) + choice.hint;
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
          foregroundColor: "#18181B",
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
      "0":  { major: "C Major",  minor: "A Minor",   acc: "0 ♯ / 0 ♭", leading: "G → G♯", abc: "K:C\nC4 |]" },
      "1s": { major: "G Major",  minor: "E Minor",   acc: "F♯ (1♯)", leading: "D → D♯", abc: "K:G\nG4 |]" },
      "2s": { major: "D Major",  minor: "B Minor",   acc: "F♯, C♯ (2♯)", leading: "A → A♯", abc: "K:D\nD4 |]" },
      "3s": { major: "A Major",  minor: "F♯ Minor",  acc: "F♯, C♯, G♯ (3♯)", leading: "E → E♯", abc: "K:A\nA4 |]" },
      "4s": { major: "E Major",  minor: "C♯ Minor",  acc: "F♯, C♯, G♯, D♯ (4♯)", leading: "B → B♯", abc: "K:E\nE4 |]" },
      "5s": { major: "B Major",  minor: "G♯ Minor",  acc: "F♯, C♯, G♯, D♯, A♯ (5♯)", leading: "F♯ → F𝄪", abc: "K:B\nB4 |]" },
      "6s": { major: "F♯ Major", minor: "D♯ Minor",  acc: "F♯, C♯, G♯, D♯, A♯, E♯ (6♯)", leading: "C♯ → C𝄪", abc: "K:F#\nF4 |]" },
      "1f": { major: "F Major",  minor: "D Minor",   acc: "B♭ (1♭)", leading: "C → C♯", abc: "K:F\nF4 |]" },
      "2f": { major: "B♭ Major", minor: "G Minor",   acc: "B♭, E♭ (2♭)", leading: "F → F♯", abc: "K:Bb\nB4 |]" },
      "3f": { major: "E♭ Major", minor: "C Minor",   acc: "B♭, E♭, A♭ (3♭)", leading: "B♭ → B♮", abc: "K:Eb\nE4 |]" },
      "4f": { major: "A♭ Major", minor: "F Minor",   acc: "B♭, E♭, A♭, D♭ (4♭)", leading: "E♭ → E♮", abc: "K:Ab\nA4 |]" },
      "5f": { major: "D♭ Major", minor: "B♭ Minor",  acc: "B♭, E♭, A♭, D♭, G♭ (5♭)", leading: "A♭ → A♮", abc: "K:Db\nD4 |]" },
      "6f": { major: "G♭ Major", minor: "E♭ Minor",  acc: "B♭, E♭, A♭, D♭, G♭, C♭ (6♭)", leading: "D♭ → D♮", abc: "K:Gb\nG4 |]" },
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
    const bootKeySigAbc = () => {
      if (window.ABCJS) {
        updateKeySig();
      } else {
        setTimeout(bootKeySigAbc, 50);
      }
    };
    keysigSelect.addEventListener("change", updateKeySig);
    updateKeySig();
    bootKeySigAbc();
  }

  // Transposing Instruments Calculator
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

      document.getElementById("tr-result").innerHTML = outNote.replace(/([♭♯])/g, '<span class="acc">$1</span>');
      const exp = document.getElementById("tr-explanation");
      const tpl = expTemplates[lang] || expTemplates.en;
      const name = rule.name[lang] || rule.name.en;
      const iv = rule.interval[lang] || rule.interval.en;
      exp.innerHTML = dir === "to-sounding"
        ? tpl.sounding(name, iv, displayNote(note), outNote)
        : tpl.written(name, iv, displayNote(note), outNote);
    };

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

  // 5-Question Grade 5 Readiness Check (grade-5-guide.html)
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
