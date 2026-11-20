PImage mapImage;
Table samples;

//drag and explore
boolean dragging = false;
float explorerX = 826;
float explorerY = 355;
int selectedLocation = -1;

//test strip selection
int firstStrip = 0;
int selectedStrip = 0;

//my canal coordinates. matching x and y coordinates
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

void setup() {
  size(1100,700);
  smooth();
 
  mapImage = loadImage("mapimage.png");
  
  samples = loadTable("100 DATA PROJECT OBSERVATIONS.csv", "header");
  if (samples != null) {
    println("CSV rows loaded: " + samples.getRowCount());
    printArray(samples.getColumnTitles());
  }
  
  textFont(createFont("Arial", 14));
  
  locationColours = new color[] {
    color(180,100,255),
    color(255,57,3),
    color(70,240,120),
    color(255,170,50)
  };
  
  //select bridge A when the sketch opens
  checkLocation();
}



void draw() {
  background(20,30,40);
  
  //display map image
  if (mapImage != null) {
    image(mapImage, 0, 0, width, height);
  }
  
  
  
  drawCanal();
  drawLocations();
  drawExplorer(); //draws the white marker at explorerX, explorerY
  drawKey();
  drawTitle();
  drawDataPanel();
  
  if (dragging ||
    dist(mouseX, mouseY, explorerX, explorerY) < 25) {
    cursor(HAND);
  } else {
    cursor(ARROW);
  }
}

  
//draw one layer of the canal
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

void drawLocations() {
  for (int i = 0; i < 4; i++) {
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


//key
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
  
  if (samples == null) {
    text("CSV could not be loaded", 50,550);
  } else if (samples.getColumnCount() < 6) {
    text("Check that your CSV has columns A too F", 50,550);
  } else if (selectedLocation >=0) {
    IntList sampleRows = getLocationRows();
    
    if (sampleRows.size() == 0) {
      text("No samples found for this location", 50, 550);
    } else {
      drawTestStrips(sampleRows, panelColour);
      drawSampleDetails(samples.getRow(sampleRows.get(selectedStrip)), panelColour);
    }
  }
}

//find the CSV rows fro the selected location
IntList getLocationRows() {
  IntList sampleRows = new IntList();
  String location = letters[selectedLocation];
  
  for (int i = 0; i < samples.getRowCount(); i++) {
    String sampleLocation = samples.getString(i,1); //column B
    
    if (sampleLocation != null && sampleLocation.trim().equalsIgnoreCase(location)) {
      sampleRows.append(i);
    }
  }
  
  return sampleRows;
}

void drawTestStrips(IntList sampleRows, color panelColour) {
  int stripCount = min(25, sampleRows.size());
  
  for (int i = 0; i < stripCount; i++) {
    //each strip starts 30 pixels after the prev one
    int x = 50 + i * 30;
    
    //outline the selected strip
    if(i == selectedStrip) {
      noFill();
      stroke(panelColour);
      strokeWeight(2);
      rect(x,518,26,100,6);
    }
    
    //strip body and decorative pads
    noStroke();
    fill(247,239,219);
    rect(x + 5,526,16,65,3);
    
    //dark green 1
    fill(35,80.42);
    rect(x + 8, 532, 10, 9, 2);
    
    //dark green 2
    fill(42, 116, 62);
    rect( x + 8, 544, 10, 9, 2);
    
    //light  green 1
    fill(128,195,87);
    rect(x + 8, 556, 10, 9, 2);
    
    //light green 2
    fill(159, 226, 158);
    rect(x + 8, 568, 10, 9, 2);
    

    //sample number from column A
    fill(255);
    textSize(10);
    textAlign(CENTER,CENTER);
    text(samples.getString(sampleRows.get(i),0), x+13, 605);
  }
  
  fill(190,210,225);
  textSize(12);
  textAlign(LEFT,BASELINE);
  text(sampleRows.size() + " / 25 samples recorded", 50, 648);
}



void drawSampleDetails(TableRow sample, color panelColour) {
  String sampleNumber = sample.getString(0); //A
  String date = sample.getString(2); //C
  String ph = sample.getString(3); //D
  String weather = sample.getString(4); //E
  String time = sample.getString(5); //F
  
  fill(14,42,54);
  stroke(100,135,155,110);
  strokeWeight(1);
  rect(830,487,210,135,10);
  
  textAlign(LEFT,BASELINE);
  fill(255);
  textSize(12);
  text("Sample " + sampleNumber, 843,506);
  
  fill(panelColour);
  textSize(25);
  text("pH " + ph, 843, 535);
  
  fill(220,232,238);
  textSize(12);
  text(date,843,555);
  text(time + " | " + weather, 843, 572);
  
  //notes from column G, when available
  if (sample.getColumnCount() > 6) {
    String notes = sample.getString(6);
    
    if (notes != null && !notes.trim().isEmpty()) {
      textAlign(LEFT, TOP);
      textSize(11);
      text(notes, 843, 581,184,34);
    }
  }
}

  
//check whether the explorer is near a location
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
  
  //start at the first strip when the location changes
  if (selectedLocation != previousLocation) {
    firstStrip = 0;
    selectedStrip = 0;
  }
}


void mousePressed() {
  if (samples != null && samples.getColumnCount() >= 6 && selectedLocation >=0) {
    IntList sampleRows = getLocationRows();
    int lastStrip = min(25, sampleRows.size());
   
   //check whether a strip was clicked
   for (int i = firstStrip; i < lastStrip; i++) {
     int x = 50 + i * 30;
     
     if (mouseX >= x && mouseX <= x + 26 && mouseY >= 519 && mouseY <= 619) {
       selectedStrip = i;
       return;
     }
   } 
  
  //start dragging when the white marker is clicked
  if (dist(mouseX, mouseY, explorerX, explorerY) < 25) {
    dragging = true;
  }
  }
}

  
  
void mouseDragged() {
  if (dragging) {
    float nearestDistance = 10000;
    
    //checks every canal segment
    for(int i = 0; i < canalX.length - 1; i ++) {
      //checks position along each segment
      for(int step = 0; step <= 100; step++) {
        float amount = step/100.0;
        
        //calculates each position
        float x = canalX[i] + (canalX[i+1]-canalX[i])*amount;
        float y = canalY[i] + (canalY[i+1]-canalY[i])*amount;
        
        float distance = dist(mouseX,mouseY,x,y);
        
        //dist() measures distance between mouse and canal position being checked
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


        


    
