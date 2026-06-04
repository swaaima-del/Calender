--  Program: Calendar Printing
--  Purpose: Prints a calendar for a given year in English or French
--  Name: Muhammad Swaaim Alladee
with Ada.Text_IO;                 use Ada.Text_IO;
with Ada.Integer_Text_IO;         use Ada.Integer_Text_IO;
with Ada.Strings.Unbounded;       use Ada.Strings.Unbounded;
with Ada.Characters.Handling;     use Ada.Characters.Handling;
with Ada.Exceptions;              use Ada.Exceptions;

procedure Cal is

    type Day_Type is range 0 .. 6;

    type Month_Type is 
        (January, February, March, April, May, June,
         July, August, September, October, November, December);
    
    type Language_Type is (English, French);
    
    --  Calendar grid
    subtype Week_Range is Integer range 1 .. 6;
    subtype Day_Range  is Integer range 1 .. 7;
    subtype Month_Col  is Integer range 1 .. 3;
    subtype Month_Row  is Integer range 1 .. 4;
    
    type Month_Grid is array (Week_Range, Day_Range) of Integer;
    type Calendar_Grid is array (Month_Row, Month_Col) of Month_Grid;
    
    --  Banner Data - Stored in a 2D array for digits 0-9
    type Banner_Row is array (1 .. 5) of Character;
    type Banner_Digit is array (1 .. 7) of Banner_Row;
    type Banner_Array is array (0 .. 9) of Banner_Digit;
    
    Banner_Data : constant Banner_Array :=
        (0 => (  -- Digit 0
            (' ', ' ', '*', ' ', ' '),
            (' ', '*', ' ', '*', ' '),
            ('*', ' ', ' ', ' ', '*'),
            ('*', ' ', ' ', ' ', '*'),
            ('*', ' ', ' ', ' ', '*'),
            (' ', '*', ' ', '*', ' '),
            (' ', ' ', '*', ' ', ' ')
        ),
        1 => (  -- Digit 1
            (' ', ' ', '*', ' ', ' '),
            (' ', '*', '*', ' ', ' '),
            (' ', ' ', '*', ' ', ' '),
            (' ', ' ', '*', ' ', ' '),
            (' ', ' ', '*', ' ', ' '),
            (' ', ' ', '*', ' ', ' '),
            (' ', '*', '*', '*', ' ')
        ),
        2 => (  -- Digit 2
            (' ', ' ', '*', ' ', ' '),
            (' ', '*', ' ', '*', ' '),
            ('*', ' ', ' ', ' ', '*'),
            (' ', ' ', ' ', '*', ' '),
            (' ', ' ', '*', ' ', ' '),
            (' ', '*', ' ', ' ', ' '),
            ('*', '*', '*', '*', '*')
        ),
        3 => (  -- Digit 3
            ('*', '*', '*', '*', '*'),
            (' ', ' ', ' ', ' ', '*'),
            (' ', ' ', ' ', '*', ' '),
            (' ', ' ', '*', ' ', ' '),
            (' ', ' ', ' ', '*', ' '),
            (' ', ' ', ' ', ' ', '*'),
            ('*', '*', '*', '*', '*')
        ),
        4 => (  -- Digit 4
            (' ', ' ', ' ', '*', ' '),
            (' ', ' ', '*', '*', ' '),
            (' ', '*', ' ', '*', ' '),
            ('*', ' ', ' ', '*', ' '),
            ('*', '*', '*', '*', '*'),
            (' ', ' ', ' ', '*', ' '),
            (' ', ' ', ' ', '*', ' ')
        ),
        5 => (  -- Digit 5
            ('*', '*', '*', '*', '*'),
            ('*', ' ', ' ', ' ', ' '),
            ('*', ' ', ' ', ' ', ' '),
            ('*', '*', '*', '*', ' '),
            (' ', ' ', ' ', ' ', '*'),
            (' ', ' ', ' ', ' ', '*'),
            ('*', '*', '*', '*', ' ')
        ),
        6 => (  -- Digit 6
            (' ', ' ', '*', '*', ' '),
            (' ', '*', ' ', ' ', ' '),
            ('*', ' ', ' ', ' ', ' '),
            ('*', '*', '*', '*', ' '),
            ('*', ' ', ' ', ' ', '*'),
            ('*', ' ', ' ', ' ', '*'),
            (' ', '*', '*', '*', ' ')
        ),
        7 => (  -- Digit 7
            ('*', '*', '*', '*', '*'),
            (' ', ' ', ' ', ' ', '*'),
            (' ', ' ', ' ', '*', ' '),
            (' ', ' ', '*', ' ', ' '),
            (' ', '*', ' ', ' ', ' '),
            ('*', ' ', ' ', ' ', ' '),
            ('*', ' ', ' ', ' ', ' ')
        ),
        8 => (  -- Digit 8
            (' ', '*', '*', '*', ' '),
            ('*', ' ', ' ', ' ', '*'),
            ('*', ' ', ' ', ' ', '*'),
            (' ', '*', '*', '*', ' '),
            ('*', ' ', ' ', ' ', '*'),
            ('*', ' ', ' ', ' ', '*'),
            (' ', '*', '*', '*', ' ')
        ),
        9 => (  -- Digit 9
            (' ', '*', '*', '*', ' '),
            ('*', ' ', ' ', ' ', '*'),
            ('*', ' ', ' ', ' ', '*'),
            (' ', '*', '*', '*', '*'),
            (' ', ' ', ' ', ' ', '*'),
            (' ', ' ', ' ', ' ', '*'),
            ('*', '*', '*', '*', ' ')
        ));
    
    --  Month Names in English and French
    type Month_Name_Array is array (Month_Type) of Unbounded_String;
    
    English_Months : constant Month_Name_Array :=
        (January   => To_Unbounded_String("January"),
         February  => To_Unbounded_String("February"),
         March     => To_Unbounded_String("March"),
         April     => To_Unbounded_String("April"),
         May       => To_Unbounded_String("May"),
         June      => To_Unbounded_String("June"),
         July      => To_Unbounded_String("July"),
         August    => To_Unbounded_String("August"),
         September => To_Unbounded_String("September"),
         October   => To_Unbounded_String("October"),
         November  => To_Unbounded_String("November"),
         December  => To_Unbounded_String("December"));
    
    French_Months : constant Month_Name_Array :=
        (January   => To_Unbounded_String("Janvier"),
         February  => To_Unbounded_String("Février"),
         March     => To_Unbounded_String("Mars"),
         April     => To_Unbounded_String("Avril"),
         May       => To_Unbounded_String("Mai"),
         June      => To_Unbounded_String("Juin"),
         July      => To_Unbounded_String("Juillet"),
         August    => To_Unbounded_String("Août"),
         September => To_Unbounded_String("Septembre"),
         October   => To_Unbounded_String("Octobre"),
         November  => To_Unbounded_String("Novembre"),
         December  => To_Unbounded_String("Décembre"));
    
    --  Day Headers in English and French
    English_Days : constant String := "Su Mo Tu We Th Fr Sa";
    French_Days  : constant String := "Di Lu Ma Me Je Ve Sa";
    
    -- Function to validate year>=1582
    function IsValid (Year : in Integer) return Boolean;
    
    -- Procedure to get calendar info
    procedure ReadCalInfo 
        (Year : out Integer;
         FirstDay : out Day_Type; -- first day of week for jan
         Lang : out Language_Type);
    
    -- Function to check for leap year
    function LeapYear (Year : in Integer) return Boolean;
    
    -- Function to get days of a month
    function NumDaysInMonth 
        (Month : in Month_Type;
         Year : in Integer) return Integer;

    -- procedure for building calender
    procedure BuildCalendar 
        (Year : in Integer;
         FirstDay : in Day_Type;
         Cal_Grid : out Calendar_Grid;
         Start_Day : out Day_Type);

    -- Print year in large banner
    procedure Banner 
        (Year : in Integer;
         Indent : in Integer);
    
    -- Prints month names and week headings for a row of 3 months
    procedure PrintRowHeading
        (Row : in Month_Row;
         Lang : in Language_Type);

    -- Prints the dates for a row of 3 months
    procedure PrintRowMonth
        (Row : in Month_Row;
         Cal_Grid : in Calendar_Grid);


    --  Subprograms definitions

    function IsValid (Year : in Integer) return Boolean is
    begin
        return Year >= 1582;
    end IsValid;
    
    function LeapYear (Year : in Integer) return Boolean is
    begin
        if Year rem 400 = 0 then
            return True;
        elsif Year rem 100 = 0 then
            return False;
        elsif Year rem 4 = 0 then
            return True;
        else
            return False;
        end if;
    end LeapYear;
    
    function NumDaysInMonth 
        (Month : in Month_Type;
         Year : in Integer) return Integer is
    begin
        case Month is
            when January | March | May | July | 
                 August | October | December =>
                return 31;
            when April | June | September | November =>
                return 30;
            when February =>
                if LeapYear(Year) then
                    return 29;
                else
                    return 28;
                end if;
        end case;
    end NumDaysInMonth;
    
    procedure ReadCalInfo 
        (Year : out Integer;
         FirstDay : out Day_Type;
         Lang : out Language_Type) is
        
        Y : Integer;
        Valid_Year : Boolean;
        Lang_Choice : Character;
        
    begin
        -- Get language preference
        loop
            Put("Choose language (E)nglish or (F)rench: ");
            Get(Lang_Choice);
            Skip_Line;
            
            Lang_Choice := To_Upper(Lang_Choice);
            if Lang_Choice = 'E' then
                Lang := English;
                exit;
            elsif Lang_Choice = 'F' then
                Lang := French;
                exit;
            else
                Put_Line("Invalid choice. Please enter E or F.");
            end if;
        end loop;
        
        -- Get valid year
        loop
            Put("Enter year (>= 1582): ");
            
            -- Handle potential input errors
            begin
                Get(Y);
                Skip_Line;
                Valid_Year := IsValid(Y);
                
                if not Valid_Year then
                    Put_Line("Invalid year. Must be 1582 or later.");
                else
                    exit;
                end if;
                
            exception
                when Data_Error =>
                    Put_Line("Invalid input. Please enter a valid year.");
                    Skip_Line;
            end;
        end loop;
        
        Year := Y;
        
        -- Calculate first day of year
        declare
            Y1 : constant Integer := Year - 1;
            Day_Num : Integer;
        begin
            Day_Num := 36 + Y1 + Y1/4 - Y1/100 + Y1/400;
            FirstDay := Day_Type(Day_Num rem 7);
        end;
        
    end ReadCalInfo;
    
    procedure BuildCalendar 
        (Year : in Integer;
         FirstDay : in Day_Type;
         Cal_Grid : out Calendar_Grid;
         Start_Day : out Day_Type) is
        
        Current_Day : Day_Type := FirstDay;
        Days_In_Month : Integer;
        Day_Counter : Integer;
        
    begin
        -- Initializing grid positions
        for Row in Month_Row loop
            for Col in Month_Col loop
                for Week in Week_Range loop
                    for D in Day_Range loop
                        Cal_Grid(Row, Col)(Week, D) := 0;
                    end loop;
                end loop;
            end loop;
        end loop;
        
        -- Fill in each month
        for M in Month_Type loop
            -- Calculate row and column for this month
            declare
                Month_Num : constant Integer := Month_Type'Pos(M) + 1;
                Row : constant Month_Row := ((Month_Num - 1) / 3) + 1;
                Col : constant Month_Col := ((Month_Num - 1) rem 3) + 1;
                Week_Index : Week_Range := 1;
            begin
                Days_In_Month := NumDaysInMonth(M, Year);
                
                -- Day 1 starts at Current_Day (0-6), so we offset by that
                Day_Counter := 1;
                
                -- Fill the grid
                while Day_Counter <= Days_In_Month loop
                    -- Calculate day of week position (1-7)
                    declare
                        Day_Pos : constant Day_Range := 
                            Day_Range(Integer(Current_Day) + 1);
                    begin
                        Cal_Grid(Row, Col)(Week_Index, Day_Pos) := Day_Counter;
                        
                        -- Move to next day
                        Day_Counter := Day_Counter + 1;
                        
                        -- Update current day of week
                        if Current_Day = 6 then
                            Current_Day := 0;
                            Week_Index := Week_Index + 1;
                        else
                            Current_Day := Current_Day + 1;
                        end if;
                    end;
                end loop;
            end;
        end loop;
        
        -- Return the starting day for next year
        Start_Day := Current_Day;
        
    end BuildCalendar;
    
    procedure Banner 
        (Year   : in Integer;
         Indent : in Integer) is
        
        Year_Str : constant String := Integer'Image(Year);
        Digit_Arr : array (1 .. 4) of Integer;
        
    begin
        -- Extract digits
        for I in 1 .. 4 loop
            Digit_Arr(I) := Integer'Value(Year_Str(I+1 .. I+1));
        end loop;
        
        -- Print each row of the banner
        for Row in 1 .. 7 loop
            -- Apply indent
            for S in 1 .. Indent loop
                Put(' ');
            end loop;
            
            -- Print each digit side by side
            for D in 1 .. 4 loop
                for Col in 1 .. 5 loop
                    if Banner_Data(Digit_Arr(D))(Row)(Col) = '*' then
                        Put(Character'Val(48 + Digit_Arr(D)));
                    else
                        Put(' ');
                    end if;
                end loop;
                -- Space between digits
                Put(' ');
            end loop;
            
            New_Line;
        end loop;
        
        -- Add blank line after banner
        New_Line;
    end Banner;
    
    procedure PrintRowHeading
        (Row : in Month_Row;
         Lang : in Language_Type) is
        
        Month_Names : Month_Name_Array;
        Day_Header : String(1 .. 20);
        
    begin
        -- Select language
        if Lang = English then
            Month_Names := English_Months;
            Day_Header := English_Days;
        else
            Month_Names := French_Months;
            Day_Header := French_Days;
        end if;
        
        -- Print month names for this row
        for Col in Month_Col loop
            declare
                Month_Num : constant Integer := (Row - 1) * 3 + Col;
                Month : constant Month_Type := Month_Type'Val(Month_Num - 1);
                Month_Name : constant String := To_String(Month_Names(Month));
            begin
                -- Center month name in 20-character field
                Put(Month_Name);
                
                -- Pad to 20 characters
                for I in Month_Name'Length + 1 .. 20 loop
                    Put(' ');
                end loop;
                
                -- Print separator between months
                if Col < 3 then
                    Put("  ");
                end if;
            end;
        end loop;
        New_Line;
        
        -- Print day headers for this row
        for Col in Month_Col loop
            Put(Day_Header);
            if Col < 3 then
                Put("  ");
            end if;
        end loop;
        New_Line;
    end PrintRowHeading;

    procedure PrintRowMonth
        (Row : in Month_Row;
         Cal_Grid : in Calendar_Grid) is
    begin
        -- Print 6 weeks for each month in this row
        for Week in Week_Range loop
            for Col in Month_Col loop
                for Day in Day_Range loop
                    declare
                        Day_Num : constant Integer := Cal_Grid(Row, Col)(Week, Day);
                    begin
                        if Day_Num = 0 then
                            Put("  ");
                        else
                            -- Align dates
                            Put(Day_Num, Width => 2);
                        end if;
                        if Day < 7 then
                            Put(' '); --space between days
                        end if;
                    end;
                end loop;
  
                if Col < 3 then
                    Put("  "); -- Separator between months
                end if;
            end loop;
            New_Line;
        end loop;
    end PrintRowMonth;
    

    --  Main Program

    Input_Year : Integer;
    First_Day : Day_Type;
    Language : Language_Type;
    Calendar : Calendar_Grid;
    Next_Year_Day : Day_Type;
    
begin
    -- Display program header
    Put_Line("=========================================");
    Put_Line("         Calendar Printing Program");
    Put_Line("=========================================");
    New_Line;
    
    -- Get input from user
    ReadCalInfo(Input_Year, First_Day, Language);
    New_Line;
    
    -- Build the calendar structure
    BuildCalendar(Input_Year, First_Day, Calendar, Next_Year_Day);

    -- Print banner with year
    Banner(Input_Year, 20);  -- Indent 20 spaces to center
    
    -- Print each row of months
    for Row in Month_Row loop
        -- Print month names and day headers
        PrintRowHeading(Row, Language);
        
        -- Print the dates
        PrintRowMonth(Row, Calendar);
        
        -- Blank line between rows
        New_Line;
    end loop;
    
    -- Print footer
    Put_Line("=========================================");
    
exception  -- exception handling
    when E : others =>
        Put_Line("An unexpected error occurred:");
        Put_Line("Exception name: " & Exception_Name(E));
        Put_Line("Exception message: " & Exception_Message(E));
        
end Cal;