
export function isValidIncident(incident) {
  return Boolean(
    incident &&
    typeof incident.title === "string" &&
    incident.title.trim().length > 0
  );
}

export function getIncidentStatus(incident) {
  if (incident.resolved === true) {
    return "resolved";
  }

  return "open";
}

export function getIncidentCount(incidents) {
  return incidents.length;
}
