<!--
A filled-in acceptance checklist, from the Boswell change that chapter 09 follows: make the slide-out
menus scroll again, and close them on a press outside. Each line is ticked, with its proof after the
dash. A "QA case" is a numbered case of manual testing. The marker comments use the blueprint's names.
-->

## Acceptance checklist

<!-- checklist:start -->
- [x] AC1 The phone menu scrolls to the items below the screen — `test/system/navigation_sheet_test.rb` "scrolls the phone menu to the items below the screen"; QA case 2
- [x] AC2 A press outside the phone menu closes it — `test/system/navigation_sheet_test.rb` "closes the phone menu on a press outside it"; QA case 3
- [x] AC3 A press that starts inside the menu and is released outside it keeps it open — `test/system/navigation_sheet_test.rb` "keeps the phone menu open when a press inside it is released outside it"
- [x] AC4 The account menu (same component, same break: head row hidden) shows its head and closes on a press outside — `test/views/layouts/navigation/account_menu_test.rb` "wires the account menu to dialog_controller's press-outside actions" (the behavior is the phone menu's system test); QA cases 4, 5
<!-- checklist:end -->
