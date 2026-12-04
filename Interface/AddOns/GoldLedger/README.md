# Gold Ledger

Shows which AH activity actually makes gold on the bank alt, so the daily routine (see `gold.md`) can drop what loses deposits and do more of what sells.

## What it does
- **Ledger:** when you take AH mail (Blizzard "Open All", Postal, or by hand) it records sales (net gold after the AH cut), expiries, cancels and won auctions per item. Account-wide.
- **Price history:** after each Auctionator scan (and when the AH closes) it saves one price per day, for 30 days, for every logged or watched item.
- **Reports** in chat.

It never buys, posts or clicks anything.

## Commands
| Command | Shows |
| :--- | :--- |
| `/gl` | Top 15 items by net gold, with sell-through % and current vs median price |
| `/gl all` | Every logged item |
| `/gl deals` | Watched items listed under 70% of their median (needs 3+ days of scans) |
| `/gl watch <item>` | Add an item (shift-click its link or type the name) |
| `/gl unwatch <item>` / `/gl list` | Manage the watch list |
| `/gl scan` | Save today's prices now |
| `/gl reset` | Wipe the ledger, keep the watch list |

## Reading it
- **Sell-through** = sold / (sold + expired + cancelled). Under ~50% means deposits are eating the margin.
- **Net** = gold from sales after the cut, minus what won auctions cost. Crafting mats bought as commodities may not be mailed, so for crafts compare net against CraftProfit's mat cost.

## Limits (v0.1)
- Needs Auctionator for prices; the ledger works without it.
- Mail subjects are matched with the client's own strings, so non-English clients should work, but only enUS is tested.
- Lost deposits on expiry aren't known from mail, so they show as an expiry count, not gold.
