(function () {
  // Mobile nav toggle
  const toggle = document.querySelector("[data-nav-toggle]");
  const nav = document.querySelector("[data-nav-links]");
  if (toggle && nav) {
    toggle.addEventListener("click", () => {
      nav.classList.toggle("open");
    });
  }

  // Interactive Grade 5 Socratic Demo on Homepage
  const demoButtons = document.querySelectorAll("[data-demo-choice]");
  const demoFeedback = document.querySelector("[data-demo-feedback]");
  if (demoButtons.length && demoFeedback) {
    demoButtons.forEach((btn) => {
      btn.addEventListener("click", () => {
        demoButtons.forEach((b) => b.classList.remove("correct", "wrong"));
        const isCorrect = btn.getAttribute("data-correct") === "true";
        if (isCorrect) {
          btn.classList.add("correct");
          demoFeedback.className = "hint-box success";
          demoFeedback.innerHTML =
            "<strong>Correct: B♭4 (a major 2nd lower).</strong> Clarinet in B♭ sounds a major 2nd lower than written—so written C5 sounds B♭4. Deterministic engine verified.";
        } else {
          btn.classList.add("wrong");
          demoFeedback.className = "hint-box";
          const hint = btn.getAttribute("data-hint") || "Does a Clarinet in B♭ sound higher or lower than written?";
          demoFeedback.innerHTML =
            "<strong>Socratic Hint:</strong> " + hint;
        }
        demoFeedback.hidden = false;
      });
    });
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

  // UK/US Note-Value & Italian Terms Glossary Filter
  const glossarySearch = document.querySelector("[data-glossary-search]");
  const glossaryRows = document.querySelectorAll("[data-glossary-row]");
  if (glossarySearch && glossaryRows.length) {
    glossarySearch.addEventListener("input", () => {
      const q = glossarySearch.value.trim().toLowerCase();
      glossaryRows.forEach((row) => {
        const text = row.textContent.toLowerCase();
        row.style.display = text.includes(q) ? "" : "none";
      });
    });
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
