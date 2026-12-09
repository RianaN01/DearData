//store the map and CSV data 
PImage mapImage;
Table samples;

//stores all the water sample objects
ArrayList<WaterSample> waterSamples = new ArrayList<WaterSample>();

//track the explorer position and current user selection
boolean dragging = false;
float explorerX = 826;
float explorerY = 355;
int selectedLocation = -1;

//test strip selection
int selectedStrip = 0;

//my canal coordinates. matching x and y coordinates which define the canal path
float[] canalX = {
  129,191,242,304,353,413,
  494,613,711,759,792,826
};

float[] canalY = {
  403,399,368,312,265,256,
  284,303,314,328,360,355
};

//approx location positions along canal
int[] locationPositions = {1,6,7,11};

String[] letters = {"D","C","B","A"};

String[] names = {
  "Regent's Canal Towpath",
  "City Road Lock 5",
  "Haggerston Bridge",
  "Cat and Mutton Bridge"
};


color[] locationColours;

//initialise the sketch and load external resources
void setup() {
  size(1100,700);
  smooth();
 
  mapImage = loadImage("mapimage.png");
  
  samples = loadTable("100 DATA PROJECT OBSERVATIONS.csv", "header");
  
  textFont(createFont("Arial", 14));
  
  locationColours = new color[] {
    color(180,100,255),
    color(255,57,3),
    color(70,240,120),
    color(255,170,50)
  };
  
  //create on WaterSample object for each CSV row and checks there's at least 6 columns
  if  (samples != null && samples.getColumnCount() >= 6) {
    
    println("CSV rows loaded: " + samples.getRowCount());
    printArray(samples.getColumnTitles());
    
    for (int i = 0; i < samples.getRowCount(); i++) {
      TableRow row = samples.getRow(i);
      String notes = "";
      if (samples.getColumnCount() > 6) {
        notes = row.getString(6);
      }
      
      WaterSample sample = new WaterSample(
      row.getString(0),
      row.getString(1),
      row.getString(2),
      row.getString(3),
      row.getString(4),
      row.getString(5),
      notes
    );
    waterSamples.add(sample);
    }
    
    println("WaterSample objects created: " + waterSamples.size());
    
    //check how many samples each location has
    for (int i = 0; i < letters.length; i++) {
      println(letters[i] + ": " + getLocationSamples(letters[i]).size() + " samples");
    }
  } else {
    println("CSV missing or missing required columns A to F");
  }
  
     
      
  //select bridge A when the sketch opens
  checkLocation();
}

//redraw the map and interactive interface each frame
void draw() {
  background(20,30,40);
  
  //display map image
  if (mapImage != null) {
    image(mapImage, 0, 0, width, height);
  }
  
  
  //custom method calls
  drawCanal();
  drawWaterFlow(); // NEW: animated water movement
  drawLocations();
  drawExplorer(); //draws the white marker at explorerX, explorerY
  drawKey();
  drawTitle();
  drawDataPanel();
  
  //show a cursor when the exploer can be dragged
  if (dragging ||
    dist(mouseX, mouseY, explorerX, explorerY) < 25) {
    cursor(HAND);
  } else {
    cursor(ARROW);
  }
}

  
//draw a reusable canal layer with the given thickness and colour
void canalLayer(float thickness, color shade) {
  noFill();
  stroke(shade);
  strokeWeight(thickness);
  strokeCap(ROUND);
  strokeJoin(ROUND);
  
  beginShape();
  
  for (int i = 0; i < canalX.length; i++) {
    vertex(canalX[i], canalY[i]);
  }
  
  endShape();
}

//layer transparent and solid strokes to create a glow effect
void drawCanal() {
  //wide transparent layers to create glow effect
  canalLayer(68, color(0,120,255,10));
  canalLayer(58, color(0,130,255,18));
  canalLayer(48, color(0,140,255,30));
  canalLayer(39, color(0,150,255,65));
  
  //main canal and bright centre
  canalLayer(30, color(0,115,235));
  canalLayer(24, color(0,155,255));
  canalLayer(15, color(0,180,255));
  canalLayer(2, color(135,235,255,200));
}

//draw colour-coded sampling locations
void drawLocations() {
  for (int i = 0; i < locationPositions.length; i++) {
    int position = locationPositions[i];
    
    float x = canalX[position];
    float y = canalY[position];
    
    //coloured glow of canal
    noStroke();
    fill(locationColours[i],40);
    circle(x,y,46);
    
    //outer ring
    noFill();
    stroke(locationColours[i],160);
    strokeWeight(2);
    circle(x,y,32);
    
    //highlight the selected location
    if (selectedLocation == i) {
      circle(x,y,46);
    }
    
    //location dot
    fill(locationColours[i]);
    stroke(10,30,40);
    circle(x,y,20);
    
    //letter below the dot
    fill(255);
    textSize(14);
    textAlign(CENTER,CENTER);
    text(letters[i], x,y+32);
  }
}

//New: animated water flow along the canal path
void drawWaterFlow() {
  
  //calculate the total length of the canal
  float totalLength = 0;
  
  for (int i = 0; i < canalX.length - 1; i++) {
    totalLength += dist( canalX[i], canalY[i], canalX[i+1], canalY[i+1]);
  }
  
  //create 30 moving blue highlights in 10 groups of 3
  for (int flow = 0; flow < 30; flow++) {
    
    int group = flow/3;
    int position = flow % 3;
    
    float spacing = group * (totalLength / 10.0) + position * 24;
    //loop the animation back to the start of the canal
    float progress = (frameCount * 2.2 + spacing) % totalLength;
    
    float travelled = 0;
 
    //follow each segment of the canal
    for (int i = 0; i < canalX.length - 1; i++) {
      
      float segmentLength = dist(canalX[i], canalY[i], canalX[i+1], canalY[i+1]);
      
      //find the segment containing the current highlight
      if (progress <= travelled + segmentLength) {
        
        float amount = (progress - travelled) / segmentLength;
        
        //find the highlight's position
        float x = canalX[i] + (canalX[i+1] - canalX[i]) * amount;
        float y = canalY[i] + (canalY[i+1] - canalY[i]) * amount;
        
        //calculate the segment direction to align the highlight
        float directionX = (canalX[i+1] - canalX[i]) / segmentLength;
        float directionY = (canalY[i+1] - canalY[i]) / segmentLength;
        
        //draw a thicker glowing blue line
        stroke(255,255,255,255);
        strokeWeight(4);
        strokeCap(ROUND);
        
        line(
        x - directionX * 9,
        y - directionY * 9,
        x + directionX * 9,
        y + directionY * 9);
        
        break;
      }
      
      travelled += segmentLength;
    }
  }
}

  
//draw the glowing white explorer marker
void drawExplorer() {
  noStroke();
  
  //glow around the white marker
  fill(180,230,255,25);
  circle(explorerX,explorerY,44);
  
  fill(180,230,255,60);
  circle(explorerX,explorerY,30);
  
  //white marker
  fill(255);
  circle(explorerX,explorerY,17);
}


//colour-coded location key
void drawKey() {
  //rounded key box on top right
  noStroke();
  fill(10,30,40);
  rect(870,50,200,250,20);
  
  //key heading
  fill(255);
  textAlign(LEFT,BASELINE);
  textSize(20);
  text("LOCATION KEY", 885,85);
  
  //location D - purple
  fill(180,100,255);
  circle(890,125,14);
  
  fill(255);
  textSize(12);
  text("D - Regent's Canal", 905,123);
  text("Towpath",905,138);
  
  //location C - red
  fill(255,57,3);
  circle(890,170,14);
  
  fill(255);
  text("C - City Road Lock 5",905,175);
  
  //location B - green
  fill(70,240,120);
  circle(890,215,14);
  
  fill(255);
  text("B - Haggerston",905,213);
  text("Bridge",905,228);
  
  //location A - orange
  fill(255,170,50);
  circle(890,260,14);
  
  fill(255);
  text("A - Cat and Mutton",905,258);
  text("Bridge",905,273);
}

//display the project title and dataset summary
void drawTitle() {
  
  //rounded title box
  noStroke();
  fill(10,30,40);
  rect(20,15,535,85,20);
  
  //title
  fill(255);
  textSize(28);
  textAlign(LEFT,BASELINE);
  text("CANAL WATER pH ANALYSIS",35,50);
  
  //subtitle
  fill(180,200,220);
  textSize(15);
  text("100 samples - 4 locations",35,78);
}

//update the data panel based on the selected location
void drawDataPanel() {
  String heading = "Explore the canal";
  String subtitle = "Drag the white marker to a coloured location";
  color panelColour = color(120,170,200);
  
  if (selectedLocation >= 0) {
    heading = letters[selectedLocation] + " - " + names[selectedLocation];
    subtitle = "Click a test strip to see the sample details";
    panelColour = locationColours[selectedLocation];
  }
  
  //taller panel to make space for the strips and sample notes
  fill(10,30,40,248);
  stroke(panelColour,190);
  strokeWeight(1.5);
  rect(30,445,1040,220,18);
  
  //heading panel
  fill(255);
  textSize(20);
  textAlign(LEFT,BASELINE);
  text(heading,50,478);
  
 
  //subtitle panel
  fill(panelColour);
  textSize(13);
  text(subtitle,50,501);
  
  //handle missing or incompete CSV data
  if (samples == null) {
    text("CSV could not be loaded", 50,550);
    
  } else if (samples.getColumnCount() < 6) {
    text("Check that your CSV has columns A too F", 50,550);
    
  } else if (selectedLocation >=0) {
    
    //get the WaterSample objects for this location
    ArrayList<WaterSample> locationSamples = getLocationSamples(letters[selectedLocation]);
    
    if (locationSamples.size() == 0) {
      text("No samples found for this location", 50,550);
      
    } else {
      drawTestStrips(locationSamples,panelColour);
      
      //selected object displays its own sample details
      int safeIndex = constrain(
      selectedStrip,
      0,
      min(25,locationSamples.size()) - 1);
      
      WaterSample selectedSample = locationSamples.get(safeIndex);
      selectedSample.displayDetails(panelColour);
    }
  }
}

//return WaterSample matching the requested location
ArrayList<WaterSample> getLocationSamples(String letter) {
  
  ArrayList<WaterSample> result = new ArrayList<WaterSample>();
  
  for (WaterSample sample : waterSamples) {
    
    if (sample.location != null && sample.location.trim().equalsIgnoreCase(letter)) {
      result.add(sample);
    }
  }
  return result;
}

    
//display up to 25 test strips for the selected location
void drawTestStrips(ArrayList<WaterSample> locationSamples, color panelColour) {
  
  int stripCount = min(25, locationSamples.size());
  for (int i = 0; i < stripCount; i++) {
    int x = 50 +i * 30;
    
    //each object draws its own test strip
    WaterSample sample = locationSamples.get(i);
    
    sample.displayStrip(x, i == selectedStrip, panelColour);
  } 
  
  fill(190,210,225);
  textSize(12);
  textAlign(LEFT,BASELINE);
  
  text(locationSamples.size() + " / 25 samples recorded", 50, 648);
}

  
  
//find the nearest sampling location within 35 pixels
void checkLocation() {
  int previousLocation = selectedLocation;
  
  selectedLocation = -1;
  float nearestDistance = 35;
  
  for(int i = 0; i < locationPositions.length; i++) {
    
    int position = locationPositions[i];
    
    float distance = dist(explorerX, explorerY, canalX[position], canalY[position]);
    
    if (distance < nearestDistance) {
      nearestDistance = distance;
      selectedLocation = i;
    }
  }
  
  //reset the strip selection when the location changes
  if (selectedLocation != previousLocation) {
    selectedStrip = 0;
  }
}


//handle mouse interactions
void mousePressed() {
  
  //marker can be dragged even between locations
  if (dist(mouseX,mouseY,explorerX,explorerY) < 25) {
    dragging = true;
    return;
  }
   
   //check whether a strip was clicked
   if (samples != null && samples.getColumnCount() >= 6 && selectedLocation >= 0) {
     
     ArrayList<WaterSample> locationSamples = getLocationSamples(letters[selectedLocation]);
     
     int stripCount = min(25,locationSamples.size());
     
     for(int i = 0; i < stripCount; i++) {
       int x = 50 + i * 30;
       
       if (mouseX >= x && mouseX <= x + 26 && mouseY >= 519 && mouseY <= 619) {
       selectedStrip = i;
       return;
     }
   } 
   }
}

  
//keep the explorer on the canal while dragging 
void mouseDragged() {
  if (dragging) {
    float nearestDistance = 10000;
    
    //checks every canal segment
    for(int i = 0; i < canalX.length - 1; i ++) {
      
      //checks 101 positions along each canal segment
      for(int step = 0; step <= 100; step++) {
        
        float amount = step/100.0;
        
        //calculates each position
        float x = canalX[i] + (canalX[i+1]-canalX[i])*amount;
        float y = canalY[i] + (canalY[i+1]-canalY[i])*amount;
        
        float distance = dist(mouseX,mouseY,x,y);
        
        //dist() measures distance between mouse and canal position being checked
        //update the nearest position
        if (distance < nearestDistance) {
          nearestDistance = distance;
          explorerX = x;
          explorerY = y;
        }
      }
    }
    
    //update the panel after finding the marker's new position
    checkLocation();
  }
}

//when mouse released, white dot stops moving
void mouseReleased() {
  dragging = false;
}


//my own class - represents one object per water sample
class WaterSample {
  
  //attributes of each water sample
  String number;
  String location;
  String date;
  String ph;
  String weather;
  String time;
  String notes;
  
  //constructor. initialise sample attributes using CSV data
  WaterSample(String number, String location, String date, String ph, String weather, String time, String notes) {
    
    this.number = number;
    this.location = location;
    this.date = date;
    this.ph = ph;
    this.weather = weather;
    this.time = time;
    this.notes = notes;
  }
  
  //draw the sample strip and highlight it when selected
  void displayStrip (int x, boolean isSelected, color panelColour) {
    
    //highlight selected strip
    if (isSelected) {
      noFill();
      stroke(panelColour);
      strokeWeight(2);
      rect(x,518,26,100,6);
    }
    
    //strip body
    noStroke();
    fill(247,239,219);
    rect(x+5,526,16,65,3);
    
    //green indicator pads
    fill(35,80,42);
    rect(x+8,532,10,9,2);
    
    fill(42,116,62);
    rect(x+8,544,10,9,2);
    
    fill(128,195,87);
    rect(x+8,556,10,9,2);
    
    fill(159,226,158);
    rect(x+8,568,10,9,2);
    
    //sample number
    fill(255);
    textSize(10);
    textAlign(CENTER,CENTER);
    text(number,x+13,605);
  }
  
  //display the selected sample measurement and observations
  void displayDetails(color panelColour) {
    
    fill(12,42,54);
    stroke(100,135,155,110);
    strokeWeight(1);
    rect(830,487,210,135,10);
    
    textAlign(LEFT,BASELINE);
    fill(255);
    textSize(12);
    text("Sample " + number,843,506);
    
    //pH value
    fill(panelColour);
    textSize(25);
    text("pH " + ph,843,535);
    
    //date
    fill(220,232,238);
    textSize(12);
    text(date,843,555);
    
    //time and weather
    text(time + " | " + weather, 843,572);
    
    //additional observation notes. display notes when they contain text
    if(notes != null && !notes.trim().isEmpty()) {
      
      textAlign(LEFT,TOP);
      textSize(11);
      text(notes,843,581,184,34);
    }
  }
}


        


    
