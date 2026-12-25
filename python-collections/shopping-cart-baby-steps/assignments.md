# Programming practice — Easy Mandi Mini

1. **Count quantities without count().** Input a list Milk, Bread, Milk, Butter, Milk. Produce a dictionary Milk:3, Bread:1, Butter:1. Try empty and all-same lists. Hint: use get or membership.
2. **Create a catalogue.** Each tuple stores name, price, category; dictionary keys are unique SKU strings. Given an unknown SKU, display a useful message instead of raising KeyError.
3. **Cart quantity updater.** Add two M01 and one B01, then remove one M01. Expected quantity mapping: M01:1, B01:1; expected total with prices 30 and 40: Rs 70. Reject negative quantity.
4. **Inventory validation.** Stock M01:4 and B01:0; cart M01:5, B01:1. Expected shortage codes M01 and B01. Demonstrate the difference between presence and adequate quantity.
5. **Receipt snapshot.** Checkout two milk and one bread at 30 and 40. Expected total 100; stock decreases by 2 and 1. Change the catalogue price after checkout; the old receipt must remain 100.
6. **Recommendations.** For baskets (Milk, Bread, Butter), (Milk, Bread, Butter), (Milk, Bread, Eggs), (Bread, Jam), select Milk and Bread. Expected Butter:2/3 and Eggs:1/3; no Jam or already-selected products. Try an unseen current basket.
7. **Extension challenge.** Save and reload inventory and receipts using JSON. Ensure malformed data does not overwrite a valid file. Convert loaded lists back to tuples where immutability is needed.

These are incremental assignments. The step sources and the final application are references after the learner attempts the task.
