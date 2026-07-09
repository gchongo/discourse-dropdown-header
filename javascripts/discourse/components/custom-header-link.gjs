import { tracked } from "@glimmer/tracking";
import Component from "@ember/component";
import { fn } from "@ember/helper";
import { on } from "@ember/modifier";
import { action } from "@ember/object";
import { notEmpty } from "@ember/object/computed";
import { service } from "@ember/service";
import { and, not } from "truth-helpers";
import concatClass from "discourse/helpers/concat-class";
import dIcon from "discourse/helpers/d-icon";
import DiscourseURL from "discourse/lib/url";
import { parseSettingsJson } from "../lib/parse-settings";
import CustomIcon from "./custom-icon";

function userMatchesPermission(user, permissionTitle) {
  const groups = user.groups?.map((g) => g.name) ?? [];

  if (groups.includes(permissionTitle)) {
    return true;
  }

  const trustLevelGroupMatch = permissionTitle.match(/^trust_level_(\d+)$/);

  if (trustLevelGroupMatch) {
    return user.trust_level >= parseInt(trustLevelGroupMatch[1], 10);
  }

  if (/^\d+$/.test(permissionTitle)) {
    return user.trust_level >= parseInt(permissionTitle, 10);
  }

  return false;
}

export default class CustomHeaderLink extends Component {
  @service site;
  @service currentUser;

  @tracked dropdownOpen = true;

  @notEmpty("dropdownLinks") hasDropdown;

  get shouldDisplay() {
    const permissions = parseSettingsJson(settings.security);
    const allowedGroups = permissions
      .filter((p) => Number(p.headerLinkId) === Number(this.item.id))
      .map((p) => p.title);

    if (!allowedGroups.length) {
      return true;
    }

    if (!this.currentUser) {
      return false;
    }

    return allowedGroups.some((permissionTitle) =>
      userMatchesPermission(this.currentUser, permissionTitle)
    );
  }

  get showCaret() {
    return (
      settings.show_caret_icons &&
      this.hasDropdown &&
      (!this.site.mobileView || !this.item.url)
    );
  }

  get dropdownLinks() {
    return parseSettingsJson(settings.dropdown_links).filter(
      (d) => Number(d.headerLinkId) === Number(this.item.id)
    );
  }

  @action
  toggleDropdown() {
    this.dropdownOpen = !this.dropdownOpen;
  }

  @action
  redirectToUrl(item, event) {
    if (this.site.mobileView) {
      this.toggleHeaderLinks();
    }

    if (item.newTab) {
      window.open(item.url, "_blank");
    } else {
      DiscourseURL.routeTo(item.url);
    }

    event.stopPropagation();
  }

  <template>
    {{#if this.shouldDisplay}}
      <li
        class={{concatClass
          "custom-header-link"
          (if @item.url "with-url")
          (if this.hasDropdown "has-dropdown")
          (if this.dropdownOpen "is-open")
        }}
        title={{@item.title}}
        {{(if @item.url (modifier on "click" (fn this.redirectToUrl @item)))}}
        {{(if
          (and (not @item.url) this.site.mobileView this.hasDropdown)
          (modifier on "click" this.toggleDropdown)
        )}}
      >
        <CustomIcon @icon={{@item.icon}} />
        <span class="custom-header-link-title">{{@item.title}}</span>

        {{#if this.showCaret}}
          <span class="custom-header-link-caret">
            {{dIcon "caret-down"}}
          </span>
        {{/if}}

        {{#if this.hasDropdown}}
          <ul class="custom-header-dropdown">
            {{#each this.dropdownLinks as |dropdownItem|}}
              <li
                class="custom-header-dropdown-link"
                title={{dropdownItem.title}}
                role="button"
                {{on "click" (fn this.redirectToUrl dropdownItem)}}
              >
                <CustomIcon @icon={{dropdownItem.icon}} />
                <span
                  class="custom-header-link-title"
                >{{dropdownItem.title}}</span>
                {{#if dropdownItem.description}}
                  <span
                    class="custom-header-link-desc"
                  >{{dropdownItem.description}}</span>
                {{/if}}
              </li>
            {{/each}}
          </ul>
        {{/if}}
      </li>
    {{/if}}
  </template>
}
