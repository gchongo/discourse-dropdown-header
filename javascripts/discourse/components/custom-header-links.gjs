import { tracked } from "@glimmer/tracking";
import Component from "@ember/component";
import { hash } from "@ember/helper";
import { action } from "@ember/object";
import { service } from "@ember/service";
import DButton from "discourse/components/d-button";
import concatClass from "discourse/helpers/concat-class";
import scrollLock from "discourse/lib/scroll-lock";
import closeOnClickOutside from "discourse/modifiers/close-on-click-outside";
import { i18n } from "discourse-i18n";
import { parseSettingsJson } from "../lib/parse-settings";
import CustomHeaderLink from "./custom-header-link";

export default class CustomHeaderLinks extends Component {
  @service site;

  @tracked showLinks = !this.site.mobileView;

  get headerLinks() {
    return parseSettingsJson(settings.header_links);
  }

  get shouldRender() {
    return !this.site.mobileView || settings.show_mobile_button;
  }

  get showMobileButton() {
    return this.site.mobileView && settings.show_mobile_button;
  }

  @action
  toggleHeaderLinks() {
    this.showLinks = !this.showLinks;

    if (this.site.mobileView) {
      scrollLock(this.showLinks);
    }
  }

  willDestroy() {
    super.willDestroy(...arguments);

    if (this.site.mobileView && this.showLinks) {
      scrollLock(false);
    }
  }

  <template>
    {{#if this.shouldRender}}
      <nav
        class={{concatClass
          "custom-header-links"
          (if @outletArgs.minimized "scrolling")
        }}
      >
        {{#if this.showMobileButton}}
          <span class="btn-custom-header-dropdown-mobile">
            <DButton
              class="btn-transparent btn-icon"
              @icon="square-caret-down"
              @title={{i18n "custom_header.toggle"}}
              @action={{this.toggleHeaderLinks}}
            />
          </span>
        {{/if}}

        {{#if this.showLinks}}
          <ul
            class="top-level-links"
            {{(if
              this.showMobileButton
              (modifier
                closeOnClickOutside
                this.toggleHeaderLinks
                (hash target=this.element)
              )
            )}}
          >
            {{#each this.headerLinks as |item|}}
              <CustomHeaderLink
                @item={{item}}
                @toggleHeaderLinks={{this.toggleHeaderLinks}}
              />
            {{/each}}
          </ul>
        {{/if}}
      </nav>
    {{/if}}
  </template>
}
