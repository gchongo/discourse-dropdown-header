import { apiInitializer } from "discourse/lib/api";
import { parseSettingsJson } from "../lib/parse-settings";
import CustomHeaderLinks from "../components/custom-header-links";

export default apiInitializer("1.29.0", (api) => {
  const headerLinks = parseSettingsJson(settings.header_links);

  if (!headerLinks.length) {
    return;
  }

  if (settings.links_position === "right") {
    api.headerButtons.add("dropdown-header", CustomHeaderLinks, {
      before: "auth",
    });
  } else {
    api.renderAfterWrapperOutlet("home-logo", CustomHeaderLinks);
  }
});
