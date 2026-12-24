# Navigation Tags

The `r:nav` tag for [Radiant CMS](https://github.com/radiant/radiant): menus from
the site's pages, as nested lists to style with CSS. This is
[navigation_tags](https://github.com/jomz/navigation_tags) 0.2.7 for Radiant on
Rails 8, as the gem `radiant_navigation_tags`. The old code is in `legacy/`.

    gem "radiant_navigation_tags", github: "dsatch/navigation_tags", branch: "rails8"

## Usage

    <r:nav depth="2" id="menu" />

On the page `/about/contact`, that might make:

    <ul id="menu">
      <li class="has_children parent_of_current first"><a href="/about/">About</a>
        <ul>
          <li class="current first"><a href="/about/contact/">Contact us</a></li>
        </ul>
      </li>
      <li class="has_children"><a href="/blog/">Blog</a></li>
    </ul>

Pages are in the order of the page tree's positions, and only published ones are
listed. A page with a part called `no-map` is left out, with those below it.

| Attribute | |
| --- | --- |
| `root` | Where to start: the menu is of the pages below it. Defaults to `/`. It can also go between the tags: `<r:nav>/products</r:nav>`. |
| `depth` | How many levels. Defaults to 1, with no lists within the list. |
| `expand_all` | Opens every page's list, not only those the current page is in. |
| `prepend_urls`, `append_urls` | Addresses to add before or after the others, separated by commas. For another site's, a label can follow a semicolon: `http://example.com;Other site`. |
| `labels` | Link texts for given pages: `/:Home,/about/:About us`. Otherwise it's the page's breadcrumb. |
| `ids_for_lis`, `ids_for_links` | Give each item, or link, an id from its page's slug. |
| `first_set` | Leaves out the `first` class. |

Any others, such as `id` and `class`, go on the outer list.

## Changes from the old extension

Menus of pages are as they were; the tests compare them with the old code's.
Links to other sites are fixed:

* A label after a semicolon is used as one. It was part of the address.
* With `labels` given, a link without one of its own had no text.
* They have the class `external`, which they had only with `ids_for_lis`.

The Globalize2 extension's languages aren't supported, as it isn't on Rails 8.

## Tests

    bundle install
    bundle exec rake

## Acknowledgements

Ryan Heneise wrote the original. Marty Haught, Benny Degezelle and Marcus Derencius worked on it after that. Rails 8 version by Dean Satchell.

## Licence

MIT. See [LICENSE](LICENSE).
