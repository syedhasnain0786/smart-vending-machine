.data
menu:       .asciiz "\n===== SMART VENDING MACHINE =====\n"
item1:      .asciiz "1. Chips        Price: 50  Stock: "
item2:      .asciiz "\n2. Soda         Price: 40  Stock: "
item3:      .asciiz "\n3. Chocolate    Price: 60  Stock: "
item4:      .asciiz "\n4. Cookies      Price: 30  Stock: "
item5:      .asciiz "\n5. Juice        Price: 35  Stock: "
item6:      .asciiz "\n6. Candy        Price: 20  Stock: "
item7:      .asciiz "\n7. Water Bottle Price: 25  Stock: "
item8:      .asciiz "\n8. Sandwich     Price: 55  Stock: "
adminOpt:   .asciiz "\n9. Admin Mode\n"
chooseMsg:  .asciiz "\nPlease select an option:\n[1-8] Buy an item\n[9] Admin Mode\n[0] Exit\nYour choice: "
qtyMsg:     .asciiz "Enter quantity: "
totalMsg:   .asciiz "Total amount: Rs "
moneyMsg:   .asciiz "Insert money: "
paidMsg:    .asciiz "Amount paid: Rs "
errQty:     .asciiz "Error: Quantity exceeds available stock (including items already in cart)!\n"
errQtyInv:  .asciiz "Error: Quantity must be a whole number greater than 0!\n"
errOut:     .asciiz "Sorry, this item is OUT OF STOCK!\n"
errMoneyInv:.asciiz "Error: Invalid amount entered! Your cart is kept, try checkout again.\n"
invalidOptMsg: .asciiz "Error: Invalid option, please try again!\n"
restockOkMsg:  .asciiz "Stock updated. New stock: "
itemsTitle: .asciiz "\nItems purchased:"
errMoney:   .asciiz "Error: Insufficient money! Your cart is kept, try checkout again.\n"
success:    .asciiz "\nPurchase successful!\n"
changeMsg:  .asciiz "Remaining balance: Rs "
invalidItemMsg: .asciiz "Error: Invalid item selected!\n"
againMsg:   .asciiz "\nDo you want to continue shopping?\n1. Yes\n2. No\nChoose: "
adminMsg:   .asciiz "\n--- ADMIN MODE ---\n1. View Stock\n2. Restock\n3. Exit Admin\nChoose: "
restockMsg: .asciiz "Enter quantity to ADD to stock: "
restockAgainMsg: .asciiz "\nDo you want to restock another item?\n1. Yes\n2. No\nChoose: "
errRestock: .asciiz "Error: Enter a valid whole number greater than 0!\n"
errRestockMax: .asciiz "Error: Maximum stock per item is 1000!\n"
salesMsg:   .asciiz "Total sales so far: Rs "
newline:    .asciiz "\n"
receiptMsg: .asciiz "\n--- RECEIPT ---"
passInputPrompt: .asciiz "Enter admin password: "
adminPassword:   .asciiz "1234"
passErr:    .asciiz "Incorrect password!\n"
passSuccess:.asciiz "Password correct! Entering Admin Mode...\n"
reMsg:      .asciiz "\nChoose item (1-8) to restock: "
byeMsg:     .asciiz "\nThank you for using the Smart Vending Machine!\n"

# ----- cart messages -----
cartTitle:    .asciiz "\n--- YOUR CART ---"
xMsg:         .asciiz " x "
eqMsg:        .asciiz " = Rs "
cartTotalMsg: .asciiz "\nCart total: Rs "
cartMenuMsg:  .asciiz "\n1. Add more items\n2. Checkout\n3. Cancel cart\nChoose: "
itemPrompt:   .asciiz "Enter item number (1-8): "
emptyCartMsg: .asciiz "Cart is empty!\n"
cancelMsg:    .asciiz "Cart cancelled.\n"
nm1:        .asciiz "\nChips"
nm2:        .asciiz "\nSoda"
nm3:        .asciiz "\nChocolate"
nm4:        .asciiz "\nCookies"
nm5:        .asciiz "\nJuice"
nm6:        .asciiz "\nCandy"
nm7:        .asciiz "\nWater Bottle"
nm8:        .asciiz "\nSandwich"

inputStr:   .space 16
passInput:  .space 16

            .align 2
prices:     .word 50, 40, 60, 30, 35, 20, 25, 55
stock:      .word 5, 5, 5, 5, 5, 5, 5, 5
cartQty:    .word 0, 0, 0, 0, 0, 0, 0, 0
totalSales: .word 0
itemNames:  .word item1, item2, item3, item4, item5, item6, item7, item8
shortNames: .word nm1, nm2, nm3, nm4, nm5, nm6, nm7, nm8

.text
.globl main

main:
menu_loop:
    li $v0, 4
    la $a0, menu
    syscall

    jal print_items

    li $v0, 4
    la $a0, adminOpt
    syscall

    li $v0, 4
    la $a0, chooseMsg
    syscall

    # Read choice safely (letters / empty input give -1)
    jal read_int
    move $t0, $v0
    beq $t0, 0, exit
    beq $t0, 9, check_admin_password
    blt $t0, 1, invalid_item
    bgt $t0, 8, invalid_item

    addi $t0, $t0, -1              # index 0-7, first item of the cart
    # fall into cart_add

# ================= CART: add item ($t0 = item index) =================
cart_add:
    la $t6, stock
    sll $t3, $t0, 2
    add $t6, $t6, $t3
    lw $t7, 0($t6)
    beqz $t7, cart_out

    li $v0, 4
    la $a0, qtyMsg
    syscall
    jal read_int
    move $t1, $v0

    blez $t1, cart_qty_invalid

    la $t2, cartQty
    sll $t3, $t0, 2
    add $t2, $t2, $t3
    lw $t4, 0($t2)                 # already in cart
    add $t5, $t4, $t1              # new cart quantity

    la $t6, stock
    add $t6, $t6, $t3
    lw $t7, 0($t6)                 # available stock

    bgt $t5, $t7, cart_qty_error
    sw $t5, 0($t2)                 # save to cart

cart_show:
    la $a0, cartTitle
    jal print_cart
    li $v0, 4
    la $a0, cartMenuMsg
    syscall
    jal read_int
    move $t0, $v0
    beq $t0, 1, cart_more
    beq $t0, 2, cart_checkout
    beq $t0, 3, cart_cancel
    li $v0, 4
    la $a0, invalidOptMsg
    syscall
    j cart_show

cart_more:
    li $v0, 4
    la $a0, newline
    syscall
    jal print_items
    li $v0, 4
    la $a0, newline
    syscall
    li $v0, 4
    la $a0, itemPrompt
    syscall
    jal read_int
    move $t0, $v0
    blt $t0, 1, cart_item_invalid
    bgt $t0, 8, cart_item_invalid
    addi $t0, $t0, -1
    j cart_add

cart_item_invalid:
    li $v0, 4
    la $a0, invalidItemMsg
    syscall
    j cart_show

cart_out:
    li $v0, 4
    la $a0, errOut
    syscall
    j cart_back

cart_qty_invalid:
    li $v0, 4
    la $a0, errQtyInv
    syscall
    j cart_back

cart_qty_error:
    li $v0, 4
    la $a0, errQty
    syscall

cart_back:
    jal calc_total
    beqz $v1, menu_loop            # cart still empty -> main menu
    j cart_show

cart_cancel:
    jal clear_cart
    li $v0, 4
    la $a0, cancelMsg
    syscall
    j menu_loop

# ================= CART: checkout =================
cart_checkout:
    jal calc_total
    move $t7, $v1
    beqz $t7, cart_empty

    la $a0, cartTitle
    jal print_cart

    li $v0, 4
    la $a0, newline
    syscall
    li $v0, 4
    la $a0, moneyMsg
    syscall
    jal read_int
    move $t8, $v0

    bltz $t8, cart_money_invalid
    blt $t8, $t7, cart_money_error

    # reduce stock of every item in cart
    la $t0, cartQty
    la $t1, stock
    li $t2, 0
upd_loop:
    beq $t2, 8, upd_done
    lw $t3, 0($t0)
    lw $t4, 0($t1)
    sub $t4, $t4, $t3
    sw $t4, 0($t1)
    addi $t0, $t0, 4
    addi $t1, $t1, 4
    addi $t2, $t2, 1
    j upd_loop
upd_done:
    # total sales
    lw $t5, totalSales
    add $t5, $t5, $t7
    sw $t5, totalSales

    sub $t9, $t8, $t7              # change

    li $v0, 4
    la $a0, success
    syscall
    li $v0, 4
    la $a0, receiptMsg
    syscall

    la $a0, itemsTitle
    jal print_cart                 # items + total (uses t0-t6 only)

    li $v0, 4
    la $a0, paidMsg
    syscall
    li $v0, 1
    move $a0, $t8
    syscall
    li $v0, 4
    la $a0, newline
    syscall
    li $v0, 4
    la $a0, changeMsg
    syscall
    li $v0, 1
    move $a0, $t9
    syscall
    li $v0, 4
    la $a0, newline
    syscall

    jal clear_cart

continue_loop:
    li $v0, 4
    la $a0, againMsg
    syscall
    jal read_int
    move $t0, $v0
    beq $t0, 1, menu_loop
    beq $t0, 2, exit
    li $v0, 4
    la $a0, invalidOptMsg
    syscall
    j continue_loop

cart_empty:
    li $v0, 4
    la $a0, emptyCartMsg
    syscall
    j menu_loop

cart_money_invalid:
    li $v0, 4
    la $a0, errMoneyInv
    syscall
    j cart_show

cart_money_error:
    li $v0, 4
    la $a0, errMoney
    syscall
    j cart_show

invalid_item:
    li $v0, 4
    la $a0, invalidItemMsg
    syscall
    j menu_loop

# ---------------- Admin password ----------------
check_admin_password:
    li $v0, 4
    la $a0, passInputPrompt
    syscall
    li $v0, 8
    la $a0, passInput
    li $a1, 16
    syscall

    # Strip newline / carriage return
    la $t0, passInput
strip_loop:
    lb $t1, 0($t0)
    beq $t1, 0, compare_password
    beq $t1, 10, strip_set
    beq $t1, 13, strip_set
    addi $t0, $t0, 1
    j strip_loop
strip_set:
    sb $zero, 0($t0)

compare_password:
    la $t0, passInput
    la $t1, adminPassword
compare_loop:
    lb $t2, 0($t0)
    lb $t3, 0($t1)
    bne $t2, $t3, wrong_password
    beq $t2, 0, correct_password
    addi $t0, $t0, 1
    addi $t1, $t1, 1
    j compare_loop

wrong_password:
    li $v0, 4
    la $a0, passErr
    syscall
    j menu_loop

correct_password:
    li $v0, 4
    la $a0, passSuccess
    syscall

# ---------------- Admin menu ----------------
admin_mode:
    li $v0, 4
    la $a0, adminMsg
    syscall
    jal read_int
    move $t0, $v0
    beq $t0, 1, admin_view
    beq $t0, 2, admin_restock
    beq $t0, 3, menu_loop
    li $v0, 4
    la $a0, invalidOptMsg
    syscall
    j admin_mode

admin_view:
    li $v0, 4
    la $a0, newline
    syscall
    jal print_items
    li $v0, 4
    la $a0, newline
    syscall
    li $v0, 4
    la $a0, salesMsg
    syscall
    li $v0, 1
    lw $a0, totalSales
    syscall
    li $v0, 4
    la $a0, newline
    syscall
    j admin_mode

admin_restock:
restock_loop:
    li $v0, 4
    la $a0, newline
    syscall
    jal print_items
    li $v0, 4
    la $a0, newline
    syscall

    li $v0, 4
    la $a0, reMsg
    syscall
    jal read_int
    move $t0, $v0
    blt $t0, 1, restock_invalid
    bgt $t0, 8, restock_invalid
    addi $t0, $t0, -1

    li $v0, 4
    la $a0, restockMsg
    syscall
    jal read_int
    move $t1, $v0
    blez $t1, restock_neg

    la $t2, stock
    sll $t3, $t0, 2
    add $t2, $t2, $t3
    lw $t5, 0($t2)          # old stock
    add $t5, $t5, $t1       # old + new
    bgt $t5, 1000, restock_max
    sw $t5, 0($t2)          # save total
    li $v0, 4
    la $a0, restockOkMsg
    syscall
    li $v0, 1
    move $a0, $t5
    syscall
    li $v0, 4
    la $a0, newline
    syscall

restock_again:
    li $v0, 4
    la $a0, restockAgainMsg
    syscall
    jal read_int
    move $t4, $v0
    beq $t4, 1, restock_loop
    beq $t4, 2, admin_mode
    li $v0, 4
    la $a0, invalidOptMsg
    syscall
    j restock_again

restock_invalid:
    li $v0, 4
    la $a0, invalidItemMsg
    syscall
    j restock_loop

restock_neg:
    li $v0, 4
    la $a0, errRestock
    syscall
    j restock_loop

restock_max:
    li $v0, 4
    la $a0, errRestockMax
    syscall
    j restock_loop

# ---------------- Subroutine: print all items with stock ----------------
print_items:
    la $t0, itemNames
    la $t1, stock
    li $t2, 0
pi_loop:
    beq $t2, 8, pi_done
    lw $a0, 0($t0)
    li $v0, 4
    syscall
    lw $a0, 0($t1)
    li $v0, 1
    syscall
    addi $t0, $t0, 4
    addi $t1, $t1, 4
    addi $t2, $t2, 1
    j pi_loop
pi_done:
    jr $ra

# ---------------- Subroutine: print cart, total returned in $v1 ----------------
print_cart:
    li $v0, 4                      # $a0 = title text
    syscall
    la $t0, cartQty
    la $t1, prices
    la $t2, shortNames
    li $t3, 0
    li $t5, 0                      # running total
pc_loop:
    beq $t3, 8, pc_done
    lw $t4, 0($t0)
    beqz $t4, pc_next
    lw $a0, 0($t2)
    li $v0, 4
    syscall
    li $v0, 4
    la $a0, xMsg
    syscall
    li $v0, 1
    move $a0, $t4
    syscall
    li $v0, 4
    la $a0, eqMsg
    syscall
    lw $t6, 0($t1)
    mul $t6, $t6, $t4
    add $t5, $t5, $t6
    li $v0, 1
    move $a0, $t6
    syscall
pc_next:
    addi $t0, $t0, 4
    addi $t1, $t1, 4
    addi $t2, $t2, 4
    addi $t3, $t3, 1
    j pc_loop
pc_done:
    li $v0, 4
    la $a0, cartTotalMsg
    syscall
    li $v0, 1
    move $a0, $t5
    syscall
    li $v0, 4
    la $a0, newline
    syscall
    move $v1, $t5
    jr $ra

# ---------------- Subroutine: cart total in $v1 ----------------
calc_total:
    la $t0, cartQty
    la $t1, prices
    li $t2, 0
    li $v1, 0
ct_loop:
    beq $t2, 8, ct_done
    lw $t3, 0($t0)
    lw $t4, 0($t1)
    mul $t4, $t4, $t3
    add $v1, $v1, $t4
    addi $t0, $t0, 4
    addi $t1, $t1, 4
    addi $t2, $t2, 1
    j ct_loop
ct_done:
    jr $ra

# ---------------- Subroutine: empty the cart ----------------
clear_cart:
    la $t0, cartQty
    li $t1, 0
cl_loop:
    beq $t1, 8, cl_done
    sw $zero, 0($t0)
    addi $t0, $t0, 4
    addi $t1, $t1, 1
    j cl_loop
cl_done:
    jr $ra

# ------- Subroutine: read a whole number safely -------
# returns $v0 = number, or -1 if empty / letters / symbols / more than 9 digits
read_int:
    li $v0, 8
    la $a0, inputStr
    li $a1, 16
    syscall
    la $a2, inputStr
    li $a3, 0                      # value
    li $v1, 0                      # digit count
ri_loop:
    lb $a1, 0($a2)
    beq $a1, 10, ri_done
    beq $a1, 13, ri_done
    beq $a1, 0,  ri_done
    blt $a1, 48, ri_bad
    bgt $a1, 57, ri_bad
    addi $a1, $a1, -48
    mul $a3, $a3, 10
    add $a3, $a3, $a1
    addi $v1, $v1, 1
    bgt $v1, 9, ri_bad
    addi $a2, $a2, 1
    j ri_loop
ri_done:
    beqz $v1, ri_bad               # empty input
    move $v0, $a3
    jr $ra
ri_bad:
    li $v0, -1
    jr $ra

# ---------------- Exit ----------------
exit:
    li $v0, 4
    la $a0, byeMsg
    syscall
    li $v0, 10
    syscall