#!/bin/bash

BOOK_FILE="library.txt"
CHECKOUT_FILE="checkout.txt"

# Function to display menu
show_menu() {
    echo "----------------------------------"
    echo " Sudipto Library Management System"
    echo "----------------------------------"
    echo "1. Add a Book"
    echo "2. Display All Books"
    echo "3. Display Available Books"
    echo "4. Display Checked-Out Books"
    echo "5. Search for a Book"
    echo "6. Checkout a Book"
    echo "7. Return a Book"
    echo "8. Delete a Book"
    echo "9. Exit"
    echo "----------------------------------"
    echo -n "Please select an option: "
}

# Function to add a book
add_book() {
    echo -n "Enter Book Title: "
    read title
    echo -n "Enter Book Author: "
    read author
    book_id=$(($(wc -l < $BOOK_FILE) + 1))  # Generating unique Book ID
    echo "$book_id | $title | $author | available" >> $BOOK_FILE
    echo "Book added successfully with ID $book_id."
}

# Function to display all books
display_books() {
    echo "All Books in Library:"
    if [ -f $BOOK_FILE ]; then
        cat $BOOK_FILE
    else
        echo "No books available."
    fi
}

# Function to display available books
display_available_books() {
    echo "Available Books:"
    if [ -f $BOOK_FILE ]; then
        awk -F'|' '$4 == " available" { print $0 }' $BOOK_FILE
    else
        echo "No books available."
    fi
}

# Function to display checked-out books
display_checked_out_books() {
    echo "Checked-Out Books:"
    if [ -f $CHECKOUT_FILE ]; then
        cat $CHECKOUT_FILE
    else
        echo "No books are currently checked out."
    fi
}

# Function to search for a book by ID or title
search_book() {
    echo -n "Enter Book Title or ID to Search: "
    read search
    if [ -f $BOOK_FILE ]; then
        grep -i "$search" $BOOK_FILE
        if [ $? -ne 0 ]; then
            echo "No matching book found."
        fi
    else
        echo "Library is empty."
    fi
}

# Function to checkout a book
checkout_book() {
    echo -n "Enter Book ID to Checkout: "
    read book_id
    if grep -q "$book_id" $BOOK_FILE; then
        status=$(awk -F'|' -v id="$book_id" '$1 == id {print $4}' $BOOK_FILE)
        if [ "$status" == " available" ]; then
            echo -n "Enter Your Name: "
            read name
            date_checked_out=$(date +'%Y-%m-%d')
            echo "$book_id | $name | $date_checked_out" >> $CHECKOUT_FILE
            sed -i "/^$book_id/ s/ available/ checked-out/" $BOOK_FILE
            echo "Book checked out successfully."
        else
            echo "This book is already checked out."
        fi
    else
        echo "Book with ID $book_id not found."
    fi
}

# Function to return a book
return_book() {
    echo -n "Enter Book ID to Return: "
    read book_id
    if grep -q "$book_id" $CHECKOUT_FILE; then
        # Remove the book from checkout list
        sed -i "/^$book_id/d" $CHECKOUT_FILE
        # Update the book status to available
        sed -i "/^$book_id/ s/ checked-out/ available/" $BOOK_FILE
        echo "Book returned successfully."
    else
        echo "This book was not checked out."
    fi
}

# Function to delete a book
delete_book() {
    echo -n "Enter Book ID to Delete: "
    read book_id
    if grep -q "$book_id" $BOOK_FILE; then
        # Remove from library file
        sed -i "/^$book_id/d" $BOOK_FILE
        # Remove from checkout file if the book is checked out
        sed -i "/^$book_id/d" $CHECKOUT_FILE
        echo "Book deleted successfully."
    else
        echo "Book not found."
    fi
}

# Main loop to display the menu and handle user input
while true; do
    show_menu
    read option
    case $option in
        1)
            add_book
            ;;
        2)
            display_books
            ;;
        3)
            display_available_books

;;
        4)
            display_checked_out_books
            ;;
        5)
            search_book
            ;;
        6)
            checkout_book
            ;;
        7)
            return_book
            ;;
        8)
            delete_book
            ;;
        9)
            echo "Exiting Library Management System. Goodbye!"
            exit 0
            ;;
        *)
            echo "Invalid option. Please try again."
            ;;
    esac
done
