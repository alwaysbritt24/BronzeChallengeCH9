//
//  ItemsViewController.swift
//  Lootlogger
//
//  Created by Brittany on 10/7/25.
//

import UIKit

class ItemsViewController: UITableViewController {
    
    var itemStore: ItemStore!
    
    // Computed properties to separate expensive and cheap items
    var itemsOver50: [Item] {
        return itemStore.allItems.filter { $0.valueInDollars > 50 }
    }

    var items50OrLess: [Item] {
        return itemStore.allItems.filter { $0.valueInDollars <= 50 }
    }
    
    @IBAction func addNewItem(_ sender: UIButton) {
        let newItem = itemStore.createItem()

        // Determine which section the item belongs in
        let section: Int
        if newItem.valueInDollars > 50 {
            section = 0
        } else {
            section = 1
        }

        // Get the proper index within that section
        let row: Int
        if section == 0 {
            row = itemsOver50.firstIndex(of: newItem) ?? (itemsOver50.count - 1)
        } else {
            row = items50OrLess.firstIndex(of: newItem) ?? (items50OrLess.count - 1)
        }

        let indexPath = IndexPath(row: row, section: section)
        tableView.insertRows(at: [indexPath], with: .automatic)
    }

    
    @IBAction func toggleEditingMode(_ sender: UIButton) {
        
        if isEditing {
                // Change text of button to inform user of state
                sender.setTitle("Edit", for: .normal)

                // Turn off editing mode
                setEditing(false, animated: true)
            } else {
                // Change text of button to inform user of state
                sender.setTitle("Done", for: .normal)

                // Enter editing mode
                setEditing(true, animated: true)
            }
    }
    
    override func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    override func tableView(_ tableView: UITableView,
                            numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return itemsOver50.count
        } else {
            return items50OrLess.count
        }
    }

    
    override func tableView(_ tableView: UITableView,
                            cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        // Get a new or recycled cell
        let cell = tableView.dequeueReusableCell(withIdentifier: "UITableViewCell",
                                                 for: indexPath)
        
        // Set the text on the cell with the description of the item
        // that is at the nth index of items, where n = row this cell
        // will appear in on the table view
        let item: Item
        if indexPath.section == 0 {
            item = itemsOver50[indexPath.row]
        } else {
            item = items50OrLess[indexPath.row]
        }

        
        cell.textLabel?.text = item.name
        cell.detailTextLabel?.text = "$\(item.valueInDollars)"
        
        return cell
    }
    
    override func tableView(_ tableView: UITableView,
                            commit editingStyle: UITableViewCell.EditingStyle,
                            forRowAt indexPath: IndexPath) {
        // If the table view is asking to commit a delete command...
        if editingStyle == .delete {
            let item = itemStore.allItems[indexPath.row]

            // Remove the item from the store
            itemStore.removeItem(item)

            // Also remove that row from the table view with an animation
            tableView.deleteRows(at: [indexPath], with: .automatic)
        }
    }

    override func tableView(_ tableView: UITableView,
                            moveRowAt sourceIndexPath: IndexPath,
                            to destinationIndexPath: IndexPath) {
        // Update the model
        itemStore.moveItem(from: sourceIndexPath.row, to: destinationIndexPath.row)
    }
    
    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return section == 0 ? "Items Over $50" : "Items $50 and Under"
    }

        
}

