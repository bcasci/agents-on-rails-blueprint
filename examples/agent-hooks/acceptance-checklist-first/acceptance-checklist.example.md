<!--
A filled-in acceptance checklist, for the change of chapter 09: show each customer's last order date.
The agent wrote the lines, unticked, before its first edit. It ticked each one when the result was
delivered, and put the proof after the dash. The change and the tests it names are invented.
-->

## Acceptance checklist

<!-- checklist:start -->
- [x] The customer page shows the date of the customer's last order — `test/controllers/customers_controller_test.rb` "shows the date of the last order"
- [x] The customer page shows "No orders yet" when the customer has no order — `test/controllers/customers_controller_test.rb` "shows No orders yet for a customer with no order"
- [x] The page looks right on a phone — manual testing case 1: opened at 390 pixels wide, the date stays on one line
<!-- checklist:end -->
