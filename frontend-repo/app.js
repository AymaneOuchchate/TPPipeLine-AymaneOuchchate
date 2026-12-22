const refresh = document.querySelector("#refresh");
const message = document.querySelector("#message");

function state(id, label, available) {
  const element = document.getElementById(id);
  element.textContent = label;
  element.className = available ? "available" : "unavailable";
}

async function check() {
  refresh.disabled = true;
  message.textContent = "Vérification en cours…";
  try {
    const response = await fetch("/api/status", { cache: "no-store" });
    const result = await response.json();
    state("backend", result.backend === "running" ? "Accessible" : "Indisponible",
      result.backend === "running");
    state("database", result.database === "connected" ? "Connectée" : "Non joignable",
      result.database === "connected");
    document.querySelector("#version").textContent = result.version === "unknown" ? "—" : result.version;
    message.textContent = response.ok ? "Vérification réussie." : "Vérifie les services du déploiement.";
  } catch {
    state("backend", "Indisponible", false);
    state("database", "État inconnu", false);
    document.querySelector("#version").textContent = "—";
    message.textContent = "La vérification a échoué.";
  } finally {
    refresh.disabled = false;
  }
}

refresh.addEventListener("click", check);
check();
