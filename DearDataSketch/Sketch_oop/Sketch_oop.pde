// Global Variables: Declared at the top so my entire sketch can use them.

PImage bgImage;  
//Pimage holds my canvas background image file

color shade1;
color shade2;
color shade3;
//color stores RGB values. I will use these to create 3 burgundy shades.

Table csvData;
//Table is a built-in class that loads and goes through my csv spreadsheet.

ArrayList <Observation> observations = new ArrayList <Observation> ();
//ArrayList is a dynamic list that expands automatically when i add items using add()
//Observation holds a single data record. This list stores my collection of Observation objects.

ArrayList <String> uniqueDates = new ArrayList <String> ();
// String holds text. This list stores my 29 unique date strings for timeline mapping.


//Setup Function: void means no return value. setup() runs ONCE when the sketch starts up.

void setup(){
  
  size(1400,900); 
  // size() sets canvas width (x-axis) and height (y-axis).
  
  bgImage = loadImage("bg_ombre.png");
  // loadImage() loads an image file from the sketch data folder.
  
  shade1 = color(180, 60, 85);  // Lightest Burgundy
  shade2 = color(12, 0, 32);    // Medium Burgundy
  shade3 = color(70, 0, 15);    // Darkest Burgundy
  
  csvData = loadTable("Dear Data 100.csv", "header");
  // loadTable() loads the CSV. "header" tells Processing to skip title labels in row 0.

  //Part 1: Get the unique dates from the dates column for x-axis timeline.
  
  for (int i=0; i<csvData.getRowCount(); i++){ 
    // getRowCount() gives the total number of rows so the loop knows when to stop.
    
    TableRow row = csvData.getRow(i);
    // getRow(i) fetches one spreadsheet row at position i and stores it in a TableRow(data type) container.
    
    String dateStr = row.getString("Date").trim();  
    // getString() reads text from a column. trim() removes extra spaces.
    // goes to the row we have chosen and goes to the date column and takes that date
    
    if (uniqueDates.contains(dateStr) == false) {
      // contains() checks if an item is already inside an ArrayList.
      uniqueDates.add(dateStr);
    }
  }
  
  //Part 2 collecting all the information from the csv and assigning it to variables
  
  String currentDay = ""; 
  // Tracks the current date
  
  int countL = 0;         
  // A variable that count how many non-overlapping shapes are already in that days column for Lectures band
  int countC = 0;         
  // A variable that count how many non-overlapping shapes are already in that days column for Commute band 
  int countS = 0;         
  // A variable that count how many non-overlapping shapes are already in that days column for Social band   
    
  for (int i = 0; i < csvData.getRowCount(); i++) {
    
    TableRow row = csvData.getRow(i);  

    String date          = row.getString("Date").trim();
    String personalMatch = row.getString("Personal Match").trim();
    int noItems          = row.getInt("No. Items");             
    String styleType     = row.getString("Style type").trim();
    String shadeStr      = row.getString("Shade").trim();
    String location      = row.getString("Location").trim();
    
    // Reset location counters when moving to a new calendar day, as new day mean no previous observation (shapes) in that row
    if (!date.equals(currentDay)) {
      currentDay = date;
      countL = 0;
      countC = 0;
      countS = 0;
    }
    
    // Calculations for each shapes own x-axis coordinate
    
    int dayIndex = uniqueDates .indexOf(date); 
    // indexOf() finds date index (0-28)
    int weekNumber = 1;

    if (dayIndex <= 4) {
      weekNumber = 1; // 19/10 to 23/10 (indices 0-4)
    } else if (dayIndex <= 8) {
      weekNumber = 2; // 26/10 to 30/10 (indices 5-8)
    } else if (dayIndex <= 13) {
      weekNumber = 3; // 2/11 to 6/11 (indices 9-13)
    } else if (dayIndex <= 18) {
      weekNumber = 4; // 9/11 to 13/11 (indices 14-18)
    } else if (dayIndex <= 23) {
      weekNumber = 5; // 16/11 to 20/11 (indices 19-23)
    } else if (dayIndex <= 25) {
      weekNumber = 6; // 23/11 to 27/11 (indices 24-25)
    } else {
      weekNumber = 7; // 30/11 to 01/12 (indices 26-27)
    }// Group the uniques dates into weeks
    
    float startX  = 60;                                        
    // Left screen margin (x axis starting point)
    float xStep   = 35;                                        
    // Horizontal width per day
    float weekGap = 35;                                        
    // Spacing gap between weeks
    float savedX  = startX + (dayIndex * xStep) + (weekNumber * weekGap); 
    // calculates individual x coordinates
    
    
    // Calculate savedY using location bands and location counters
    
    float savedY = 0;
    float verticalStep = 25;                                   
    // Vertical shift per person
    if (location.equals("L")) {
      float baseY = 190;                                       
      // Top Band: Lectures
      savedY = baseY + (countL * verticalStep);
      countL++;                                                
      // Increment counter by 1
    } else if (location.equals("C")) {
      float baseY = 450;                                       
      // Middle Band: Commute
       savedY = baseY + (countC * verticalStep);
      countC++;
    } else if (location.equals("S")) {
      float baseY = 710;                                       
      // Bottom Band: Social
      savedY = baseY + (countS * verticalStep);
      countS++;
    }
  
    // Instantiate Observation object(s)
    if (noItems == 1) {
      int shd = int(shadeStr);                                 


      // new allocates memory to instantiate a new object.
      Observation obs = new Observation(date, personalMatch, location, styleType, shd, savedX, savedY);
      observations.add(obs);  

    } else {
      // Multi-item overlap: split pipe strings 
      String[] items  = split(styleType, "|");                
      // split() breaks text by separator
      String[] shades = split(shadeStr, "|");  

      for (int k = 0; k < items.length; k++) {
        String itemK = items[k].trim();
        int shadeK   = int(shades[k].trim());

        // Stacked objects share the exact same (savedX, savedY) coordinates
        Observation obs = new Observation(date, personalMatch, location, itemK, shadeK, savedX, savedY);
        observations.add(obs);  
      }
    }
  }
}

// DRAW FUNCTION: draw() runs continuously to put visuals on screen.
void draw() {

  image(bgImage, 0, 0, width, height);

  // for loop to iterate over objects list
  for (Observation obs : observations) {
    obs.display(); // Calls object's display method
  }
}

// CLASS BLUEPRINT
// class defines my custom object template.
class Observation {

  // Fields (Internal data storage for each shape object)
  String dt;  
  String pm;  
  String loc;  
  String st;  
  int shd;  

  float x;  
  float y;  


  // Constructor (Initialises object fields when 'new Observation(...)' is called)
  Observation(String tempDt, String tempPm, String tempLoc, String tempSt, int tempShd, float tempX, float tempY) {
    dt  = tempDt;
    pm  = tempPm;
    loc = tempLoc;
    st  = tempSt;
    shd = tempShd;
    x   = tempX;
    y   = tempY;
  }


  // Display Method (Tells shape object how to draw itself)
  void display() {

    // Fill color based on shade tier
    if (shd == 1) {
      fill(shade1);
    } else if (shd == 2) {
      fill(shade2);
    } else if (shd == 3) {
      fill(shade3);
    }

    // Self-Anchor border outline based on personal match
    if (pm.equals("Y")) {
      stroke(0);        // Black outline
      strokeWeight(3);  // 3px border weight
    } else {
      noStroke();       // No outline
    }

    // Shapes centered at (x, y)
    rectMode(CENTER);   // Draw shapes from center

    if (st.equals("C")) {
      ellipse(x, y, 20, 20);                               // Clothes = Circle
    } else if (st.equals("A")) {
      triangle(x - 10, y + 10, x, y - 10, x + 10, y + 10); // Accessories = Triangle
    } else if (st.equals("H")) {
      rect(x, y, 20, 20);                                  // Hijab = Square
    }
  }
}


    
    
    


    

  
  
  
