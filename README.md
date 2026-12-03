# Manual Add Item -> Grocery List

Items typed into the **Add Item Manually** page now show up on the **Grocery List** page.
Data is kept in memory only (no backend yet), so it resets when the app restarts.

## How it works
1. Open **Add Item Manually**.
2. Enter an Item Name (required), plus optional Quantity, Unit, Expiration Date and Category.
3. Tap **Add to Pantry**.
4. A snackbar confirms the add. Tap **View** to open the Grocery List.
5. The item appears under **Current Items** (quantity shown as e.g. "2 Gallon", or "1" if left blank).

An empty Item Name shows an error and nothing is added.

## Files
| File | Location | Change |
|---|---|---|
| `grocery_store.dart` | `lib/` | **New.** In-memory list shared by both pages |
| `manual_add_item_page.dart` | `lib/pages/` | Form fields read, validated, and saved to the store |
| `grocery_list_page.dart` | `lib/pages/` | Reads from the shared store instead of a private list |

Every changed line is marked with a `// CHANGED` comment.

## What `grocery_store.dart` is and why it exists (the important part)

**Purpose: it is the one shared place where the grocery list lives, so different pages can see the same list.**

**The problem it solves.** Originally the grocery list was a private variable inside the Grocery List page.
In Flutter, one page cannot reach into another page's private data. So no matter what you typed on the
Add Item page, there was no way for it to land on the Grocery List page. That is why nothing happened before.

**What it does.** It moves the list out of any single page into one shared object:
- The **Add Item page** *writes* to it (`GroceryStore.instance.add(...)`).
- The **Grocery List page** *reads* from it and *listens* for changes, so it redraws the moment something is added.
- There is only ever **one** copy (a singleton), so both pages always agree.

```
 Add Item page ──add()──▶  GroceryStore  ──notifies──▶  Grocery List page
   (writes)                (the one list)                 (redraws itself)
```

**What it is not.** It is **not a database**. It only holds data in memory, so everything is lost when the
app restarts. It is a stand-in so the feature works end-to-end before the backend exists.

**Why it matters for the backend.** The pages only talk to this class and never touch the list directly.
When the backend is ready, you change the inside of `add`, `setDone` and `clearCompleted` (and load the
list from the database) and the pages keep working unchanged. Treat this file as the seam where the
database plugs in.

**Its three actions:** `add` (put an item on the list), `setDone` (tick or untick), `clearCompleted`
(remove ticked items). Each one calls `notifyListeners()`, which is what refreshes the screen.

## Known limitations
- Category and Expiration Date are collected but not used yet (the grocery list has nowhere to show them).
- The button says "Add to Pantry" but adds to the grocery list; the inventory page has no store yet.

## Hooking up the backend later
Replace the methods in `grocery_store.dart` (`add`, `setDone`, `clearCompleted`) with real
database calls. Neither page needs to change.
