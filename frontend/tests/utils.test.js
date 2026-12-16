
import { describe, it, expect } from "vitest";

import {
  isValidIncident,
  getIncidentStatus,
  getIncidentCount
} from "../src/utils.js";

describe("StatusPulse frontend tests", () => {

  it("accepts a valid incident", () => {
    const incident = {
      title: "Database unavailable"
    };

    expect(isValidIncident(incident)).toBe(true);
  });

  it("rejects an empty incident title", () => {
    const incident = {
      title: "   "
    };

    expect(isValidIncident(incident)).toBe(false);
  });

  it("returns resolved for a resolved incident", () => {
    const incident = {
      resolved: true
    };

    expect(getIncidentStatus(incident)).toBe("resolved");
  });

  it("returns open for an unresolved incident", () => {
    const incident = {
      resolved: false
    };

    expect(getIncidentStatus(incident)).toBe("open");
  });

  it("counts incidents correctly", () => {
    const incidents = [
      { title: "Incident 1" },
      { title: "Incident 2" },
      { title: "Incident 3" }
    ];

    expect(getIncidentCount(incidents)).toBe(3);
  });

});
