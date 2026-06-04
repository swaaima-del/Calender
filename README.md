# Display Calender (Ada) 

The project involved building up calender by taking the user's input of year and display it in the form of a banner and then populating the dates of the months to be displayed.

To proceed with the program, enumerated types for months, days of the week and language were defined.
Used arrays to store data for the banner of each digits for how to print them. The * character will then be the placeholder for the numbers.
Used width parameters to ensure proper alignment for output.

The main program (Cal) involves differents calls to subprograms and functions such as:

IsValid: for validating year.
ReadCalInfo: calculate first date of Jan for the given year.
LeapYear: Determines leap years.
NumDaysInMonth: return days per month.
BuildCalender: populating grid with dates.
Banner: Prints the year in form of a banner.
PrintRowHeading: Displays month names and day headers
PrintRowMonth: Prints formatted dates for the months

Exception handling to recover invalid input whilst preventing prgram from breaking.
Input and output functions, Strings and Character manipulation, and Exception handling  were supported by recognised libraries as used at the very beginning of the code.

Overall, Ada's method of readdability over writability and strong compile-time checking made this program very relaible and maintainable albeit the existing code requiring more explicit type definitions. The result is self-documenting and robust against common errors amking Ada's structured approach ideal.

### Compile with: gnatmake -Wall cal.adb
### Run with: ./cal

## Note: Make sure you have gnatmake install in your environment.

### Command to install gnat:
### sudo apt update
### sudo apt install gnat