import processing.sound.*;

PFont titleFont;
PFont buttonFont;
PFont smallFont;
SoundFile backgroundSound;

final int START_PAGE = 0;
final int ACHIEVEMENTS_PAGE = 1;
final int LEVELS_PAGE = 2;
final int LEVEL1_PAGE = 3;
final int LEVEL2_PAGE = 4;
final int LEVEL3_PAGE = 5;
final int CHALLENGE_PAGE = 6;

int currentPage = START_PAGE;

PImage startBackground;
PImage achievementsBackground;
PImage levelsBackground;
PImage level1Background;
PImage gameBackground;
PImage moonImage;
PImage cutestarImage;
PImage startButtonImage;
PImage achievementsButtonImage;
PImage level1ButtonImage;
PImage level2ButtonImage;
PImage level3ButtonImage;
PImage challengeButtonImage;
PImage snakeHeadImage;
PImage snakeBodyImage;
PImage fullHeartImage;
PImage emptyHeartImage;
PImage checkpointImage;
PImage allogeneImage;
PImage enemyImage;

final int COLS = 28;
final int ROWS = 15;
final int CELL = 30;
final int MAP_X = 80;
final int MAP_Y = 115;
final int MAX_SNAKE = COLS * ROWS;

boolean[][] walls = new boolean[COLS][ROWS];
boolean[][] allogenes = new boolean[COLS][ROWS];
boolean[][] checkpoints = new boolean[COLS][ROWS];

int[] snakeX = new int[MAX_SNAKE];
int[] snakeY = new int[MAX_SNAKE];
int snakeLength = 5;
int directionX = 0;
int directionY = 1;
int nextDirectionX = 0;
int nextDirectionY = 1;

int[] enemyX = {12, 22, 5};
int[] enemyY = {4, 10, 7};
int[] enemyDX = {1, 0, 0};
int[] enemyDY = {0, 1, 0};
int[] enemyMin = {9, 3, 5};
int[] enemyMax = {16, 11, 22};
int enemyStepCounter = 0;

int lives = 3;
int allogenesCollected = 0;
int totalAllogenes = 0;
int checkpointsCollected = 0;
int totalCheckpoints = 0;
int lastMoveTime;
int moveDelay = 280;
boolean levelWon = false;
boolean gameOver = false;
boolean snakeStarted = false;
boolean assetsLoaded = false;
boolean levelMusicPlaying = false;

void setup() {
  size(1000, 650);
  rectMode(CORNER);
  titleFont = createFont("Courier New Bold", 38);
  buttonFont = createFont("Courier New Bold", 22);
  smallFont = createFont("Courier New", 13);
  setupLevel1();

  // Asset loading. Files belong in the sketch's data folder.
  startBackground = loadAsset("background");
  gameBackground = loadAsset("background");
  snakeHeadImage = loadAsset("snakehead");
  snakeBodyImage = loadAsset("snakebodypart");
  fullHeartImage = loadAsset("fullheart");
  emptyHeartImage = loadAsset("emptyheart");
  checkpointImage = loadAsset("checkpoint");
  allogeneImage = loadAsset("allogene");
  enemyImage = loadAsset("enemy");
  moonImage = loadAsset("designicon1");
  cutestarImage = loadAsset("designicon");

  try {
    backgroundSound = new SoundFile(this, "soundtrack.mp3");
  }
  catch (Exception error) {
    println("Add soundtrack.mp3 to the data folder to enable level music.");
  }

  println("snake head loaded: " + (snakeHeadImage != null));
  println("snake body loaded: " + (snakeBodyImage != null));
  println("enemy loaded: " + (enemyImage != null));
  println("allogene loaded: " + (allogeneImage != null));
}

void draw() {
  if (currentPage == START_PAGE) {
    drawStartPage();
  } else if (currentPage == ACHIEVEMENTS_PAGE) {
    drawAchievementsPage();
  } else if (currentPage == LEVELS_PAGE) {
    drawLevelsPage();
  } else if (currentPage == LEVEL1_PAGE) {
    drawLevelPage(1);
  } else if (currentPage == LEVEL2_PAGE) {
    drawLevelPage(2);
  } else if (currentPage == LEVEL3_PAGE) {
    drawLevelPage(3);
  } else if (currentPage == CHALLENGE_PAGE) {
    drawLevelPage(4);
  }
}

PImage loadAsset(String baseName) {
  PImage asset = loadImage(baseName);
  if (asset == null) asset = loadImage(baseName + ".png");
  if (asset == null) asset = loadImage(baseName + ".jpg");
  if (asset == null) asset = loadImage(baseName + ".jpeg");
  if (asset == null) println("Missing asset: " + baseName + " (.png, .jpg, or .jpeg)");
  return asset;
}

void drawBackground(PImage pageBackground) {
  if (pageBackground != null) {
    imageMode(CORNER);
    image(pageBackground, 0, 0, width, height);
  } else {
    background(10, 10, 35);
    randomSeed(10);
    noStroke();
    for (int i = 0; i < 70; i++) {
      fill(120, 210, 255);
      circle(random(width), random(height), 2);
    }
    fill(80, 150, 190, 100);
    circle(width - 170, 150, 190);
    fill(25, 25, 65);
    circle(width - 130, 130, 170);
  }
}

void drawStartPage() {
  stopLevelMusic();
  drawBackground(startBackground);
  drawDecorativeAssets();
  rectMode(CENTER);
  fill(5, 8, 30, 175);
  stroke(0, 220, 255, 100);
  strokeWeight(1);
  rect(width / 2, 290, 470, 430, 8);

  textAlign(CENTER, CENTER);
  textFont(titleFont);
  fill(0, 220, 255);
  text("SLITHERING:", width / 2, 105);
  fill(255, 60, 200);
  text("MOON'S EMBRACE", width / 2, 165);
  textFont(smallFont);
  fill(190, 230, 245);
  text("CONNECTION LOST // STATION WAITING", width / 2, 215);
  drawButton("START", width / 2, 320, 250, 55, startButtonImage);
  drawButton("ACHIEVEMENTS", width / 2, 400, 250, 55, achievementsButtonImage);
  drawCredit();
}

void drawDecorativeAssets() {
  if (moonImage != null) {
    imageMode(CENTER);
    image(moonImage, width - 115, 105, 120, 120);
  }
  if (cutestarImage != null) {
    imageMode(CENTER);
    image(cutestarImage, 105, 115, 55, 55);
    image(cutestarImage, 875, 215, 38, 38);
    image(cutestarImage, 145, 520, 32, 32);
  }
}

void drawAchievementsPage() {
  stopLevelMusic();
  drawBackground(gameBackground);
  rectMode(CENTER);
  fill(5, 8, 30, 190);
  stroke(0, 220, 255, 100);
  rect(width / 2, 325, 620, 440, 8);
  textAlign(CENTER, CENTER);
  textFont(titleFont);
  fill(0, 220, 255);
  text("ACHIEVEMENTS", width / 2, 105);
  textFont(smallFont);
  fill(230);
  textAlign(LEFT, CENTER);
  text("FIRST SLITHER: Enter Level 1", 250, 225);
  text("ALLOGENE COLLECTOR: Collect 3 allogenes", 250, 275);
  text("CHECKPOINT HUNTER: Reach a checkpoint", 250, 325);
  text("LABYRINTH RUNNER: Enter Level 2", 250, 375);
  text("MOON SURVIVOR: Complete a level", 250, 425);
  drawBackButton();
}

void drawLevelsPage() {
  stopLevelMusic();
  drawBackground(gameBackground);
  rectMode(CENTER);
  fill(5, 8, 30, 170);
  stroke(0, 220, 255, 100);
  rect(width / 2, 315, 850, 360, 8);
  textAlign(CENTER, CENTER);
  textFont(titleFont);
  fill(0, 220, 255);
  text("LEVELS", width / 2, 95);
  drawButton("LEVEL 1", 250, 260, 220, 65, level1ButtonImage);
  drawButton("LEVEL 2", 500, 260, 220, 65, level2ButtonImage);
  drawButton("LEVEL 3", 750, 260, 220, 65, level3ButtonImage);
  drawButton("TICKING MAZE", 750, 430, 260, 55, challengeButtonImage);
  drawBackButton();
}

void drawLevel1Page() {
  drawBackground(gameBackground);
  if (!levelWon && !gameOver) {
    updateLevel1();
  }
  drawMap();
  drawHUD();
  drawSnake();
  drawEnemies();
  if (!snakeStarted && !levelWon && !gameOver) {
    textAlign(CENTER, CENTER);
    textFont(smallFont);
    fill(240);
    text("PRESS WASD OR ARROW KEYS TO START", width / 2, 95);
  }
  drawBackButton();
  if (levelWon) {
    drawMessage("LEVEL COMPLETE", "Press R to play again or B to return");
  }
  if (gameOver) {
    drawMessage("GAME OVER", "Press R to retry or B to return");
  }
}

void drawLevelPage(int selectedLevel) {
  startLevelMusic();
  drawBackground(gameBackground);
  if (!levelWon && !gameOver) updateLevel1();
  drawMap();
  drawHUD();
  drawSnake();
  drawEnemies();
  textAlign(CENTER, CENTER);
  textFont(titleFont);
  fill(0, 220, 255);
  text(selectedLevel == 4 ? "TICKING MAZE" : "LEVEL " + selectedLevel, width / 2, 75);
  if (!snakeStarted && !levelWon && !gameOver) {
    textFont(smallFont);
    fill(240);
    text("PRESS WASD OR ARROW KEYS TO START", width / 2, 95);
  }
  drawBackButton();
  if (levelWon) drawMessage("LEVEL COMPLETE", "Press R to play again or B to return");
  if (gameOver) drawMessage("GAME OVER", "Press R to retry or B to return");
}

void startLevelMusic() {
  if (backgroundSound != null && !levelMusicPlaying) {
    backgroundSound.loop();
    levelMusicPlaying = true;
  }
}

void stopLevelMusic() {
  if (backgroundSound != null && levelMusicPlaying) {
    backgroundSound.stop();
    levelMusicPlaying = false;
  }
}

void setupLevel1() {
  for (int x = 0; x < COLS; x++) {
    for (int y = 0; y < ROWS; y++) {
      walls[x][y] = false;
      allogenes[x][y] = false;
      checkpoints[x][y] = false;
    }
  }

  for (int x = 0; x < COLS; x++) {
    walls[x][0] = true;
    walls[x][ROWS - 1] = true;
  }
  for (int y = 0; y < ROWS; y++) {
    walls[0][y] = true;
    walls[COLS - 1][y] = true;
  }

  for (int x = 3; x < 10; x++) walls[x][4] = true;
  for (int x = 15; x < 24; x++) walls[x][7] = true;
  for (int x = 5; x < 13; x++) walls[x][11] = true;
  for (int y = 2; y < 7; y++) walls[18][y] = true;
  for (int y = 8; y < 13; y++) walls[8][y] = true;
  for (int y = 3; y < 10; y++) walls[25][y] = true;

  int[][] allogenePositions = {
    {3, 2}, {6, 2}, {10, 2}, {14, 2}, {21, 2},
    {3, 6}, {7, 6}, {12, 6}, {16, 6}, {22, 6},
    {3, 9}, {12, 9}, {16, 9}, {21, 9}, {23, 12},
    {3, 13}, {14, 13}, {20, 13}, {24, 13}
  };

  for (int i = 0; i < allogenePositions.length; i++) {
    int x = allogenePositions[i][0];
    int y = allogenePositions[i][1];
    if (!walls[x][y]) allogenes[x][y] = true;
  }

  int[][] checkpointPositions = {{4, 2}, {14, 6}, {22, 12}};
  for (int i = 0; i < checkpointPositions.length; i++) {
    checkpoints[checkpointPositions[i][0]][checkpointPositions[i][1]] = true;
  }

  totalAllogenes = countAllogenes();
  totalCheckpoints = checkpointPositions.length;
  resetLevel1();
}

void setupVariant(int selectedLevel) {
  moveDelay = 280;
  setupLevel1();
  if (selectedLevel == 2) {
    for (int x = 3; x <= 10; x++) walls[x][3] = true;
    for (int x = 15; x <= 24; x++) walls[x][3] = true;
    for (int y = 4; y <= 8; y++) walls[10][y] = true;
    for (int x = 10; x <= 20; x++) walls[x][8] = true;
    for (int y = 8; y <= 12; y++) walls[20][y] = true;
    for (int x = 4; x <= 12; x++) walls[x][12] = true;
    setVariantObjects(new int[][] {{6, 2}, {22, 6}, {16, 11}}, new int[][] {{4, 2}, {14, 6}, {23, 12}});
  } else if (selectedLevel == 3) {
    for (int x = 4; x <= 23; x++) if (x != 8 && x != 17) walls[x][4] = true;
    for (int y = 5; y <= 10; y++) walls[6][y] = true;
    for (int y = 5; y <= 12; y++) walls[18][y] = true;
    for (int x = 6; x <= 18; x++) if (x != 12) walls[x][10] = true;
    for (int x = 9; x <= 24; x++) walls[x][12] = true;
    setVariantObjects(new int[][] {{4, 2}, {14, 6}, {22, 11}}, new int[][] {{3, 2}, {10, 2}, {14, 2}, {22, 2}, {3, 7}, {10, 7}, {14, 7}, {22, 7}, {3, 13},
      {12, 13}, {20, 13}});
  } else if (selectedLevel == 4) {
    for (int x = 3; x <= 24; x++) if (x != 7 && x != 8 && x != 18 && x != 19) walls[x][5] = true;
    for (int x = 3; x <= 24; x++) if (x != 12 && x != 13) walls[x][9] = true;
    for (int y = 6; y <= 12; y++) if (y != 8 && y != 11) walls[13][y] = true;
    setVariantObjects(new int[][] {{5, 2}, {22, 7}, {5, 12}}, new int[][] {{4, 2}, {9, 2}, {16, 2}, {22, 2}, {4, 7}, {9, 7}, {18, 7}, {22, 7}, {4, 12},
      {9, 12}, {18, 12}, {22, 12}});
    moveDelay = 180;
  }
  resetLevel1();
}

void setVariantObjects(int[][] checkpointPositions, int[][] allogenePositions) {
  for (int x = 0; x < COLS; x++) {
    for (int y = 0; y < ROWS; y++) {
      allogenes[x][y] = false;
      checkpoints[x][y] = false;
    }
  }
  for (int i = 0; i < allogenePositions.length; i++) {
    int x = allogenePositions[i][0];
    int y = allogenePositions[i][1];
    if (!walls[x][y]) allogenes[x][y] = true;
  }
  for (int i = 0; i < checkpointPositions.length; i++) {
    int x = checkpointPositions[i][0];
    int y = checkpointPositions[i][1];
    if (!walls[x][y]) checkpoints[x][y] = true;
  }
  totalAllogenes = countAllogenes();
  totalCheckpoints = countCheckpoints();
}

void resetLevel1() {
  snakeLength = 5;
  lives = 3;
  allogenesCollected = 0;
  checkpointsCollected = 0;
  directionX = 0;
  directionY = 1;
  nextDirectionX = 0;
  nextDirectionY = 0;
  levelWon = false;
  gameOver = false;
  snakeStarted = false;
  lastMoveTime = millis();

  for (int i = 0; i < MAX_SNAKE; i++) {
    snakeX[i] = 2;
    snakeY[i] = 1 - i;
  }
  snakeX[0] = 2;
  snakeY[0] = 5;
  snakeX[1] = 2;
  snakeY[1] = 4;
  snakeX[2] = 2;
  snakeY[2] = 3;
  snakeX[3] = 2;
  snakeY[3] = 2;
  snakeX[4] = 2;
  snakeY[4] = 1;

  for (int x = 0; x < COLS; x++) {
    for (int y = 0; y < ROWS; y++) {
      if (x == 2 && y >= 1 && y <= 5) allogenes[x][y] = false;
    }
  }
}

void updateLevel1() {
  if (!snakeStarted) return;
  if (millis() - lastMoveTime < moveDelay) return;
  lastMoveTime = millis();

  if (!(nextDirectionX == -directionX && nextDirectionY == -directionY)) {
    directionX = nextDirectionX;
    directionY = nextDirectionY;
  }

  for (int i = snakeLength - 1; i > 0; i--) {
    snakeX[i] = snakeX[i - 1];
    snakeY[i] = snakeY[i - 1];
  }

  snakeX[0] += directionX;
  snakeY[0] += directionY;
  moveEnemies();
  checkLevelCollisions();
}

void moveEnemies() {
  enemyStepCounter++;
  if (enemyStepCounter % 2 != 0) return;

  for (int i = 0; i < enemyX.length; i++) {
    int newX = enemyX[i] + enemyDX[i];
    int newY = enemyY[i] + enemyDY[i];
    if (newX < enemyMin[i] || newX > enemyMax[i] || newY < enemyMin[i] || newY > enemyMax[i]) {
      enemyDX[i] *= -1;
      enemyDY[i] *= -1;
    }
    enemyX[i] += enemyDX[i];
    enemyY[i] += enemyDY[i];
  }
}

void checkLevelCollisions() {
  int headX = snakeX[0];
  int headY = snakeY[0];

  if (headX < 0 || headX >= COLS || headY < 0 || headY >= ROWS || walls[headX][headY]) {
    loseLife();
    return;
  }

  for (int i = 1; i < snakeLength; i++) {
    if (headX == snakeX[i] && headY == snakeY[i]) {
      loseLife();
      return;
    }
  }

  for (int i = 0; i < enemyX.length; i++) {
    if (headX == enemyX[i] && headY == enemyY[i]) {
      loseLife();
      return;
    }
  }

  if (allogenes[headX][headY]) {
    allogenes[headX][headY] = false;
    allogenesCollected++;
    if (allogenesCollected % 3 == 0 && snakeLength < MAX_SNAKE) {
      snakeLength++;
      snakeX[snakeLength - 1] = snakeX[snakeLength - 2];
      snakeY[snakeLength - 1] = snakeY[snakeLength - 2];
    }
  }

  if (checkpoints[headX][headY]) {
    checkpoints[headX][headY] = false;
    checkpointsCollected++;
  }

  if (allogenesCollected == totalAllogenes && checkpointsCollected == totalCheckpoints) {
    levelWon = true;
  }
}

void loseLife() {
  lives--;
  snakeLength -= 2;
  if (snakeLength <= 0 || lives <= 0) {
    snakeLength = max(0, snakeLength);
    gameOver = true;
    return;
  }

  snakeX[0] = 2;
  snakeY[0] = 5;
  directionX = 0;
  directionY = 1;
  nextDirectionX = 0;
  nextDirectionY = 0;
  snakeStarted = false;

  for (int i = 1; i < snakeLength; i++) {
    snakeX[i] = 2;
    snakeY[i] = 5 - i;
  }
  lastMoveTime = millis();
}

void drawMap() {
  rectMode(CORNER);
  for (int x = 0; x < COLS; x++) {
    for (int y = 0; y < ROWS; y++) {
      float px = MAP_X + x * CELL;
      float py = MAP_Y + y * CELL;
      if (walls[x][y]) {
        fill(75, 35, 105);
        stroke(180, 60, 220);
      } else {
        fill(12, 20, 48);
        stroke(30, 80, 120);
      }
      rect(px, py, CELL, CELL);

      if (allogenes[x][y]) {
        if (allogeneImage != null) {
          imageMode(CORNER);
          image(allogeneImage, px + 5, py + 5, CELL - 10, CELL - 10);
        } else {
          fill(255, 230, 70);
          noStroke();
          circle(px + CELL / 2, py + CELL / 2, 9);
          fill(255, 255, 180, 90);
          circle(px + CELL / 2, py + CELL / 2, 18);
        }
      }

      if (checkpoints[x][y]) {
        if (checkpointImage != null) {
          imageMode(CORNER);
          image(checkpointImage, px + 3, py + 3, CELL - 6, CELL - 6);
        } else {
          fill(255, 50, 190);
          stroke(255, 170, 240);
          ellipse(px + CELL / 2, py + CELL / 2, 21, 21);
        }
      }
    }
  }
}

void drawSnake() {
  rectMode(CORNER);
  for (int i = snakeLength - 1; i >= 0; i--) {
    float px = MAP_X + snakeX[i] * CELL;
    float py = MAP_Y + snakeY[i] * CELL;
    if (i == 0 && snakeHeadImage != null) {
      imageMode(CORNER);
      image(snakeHeadImage, px + 2, py + 2, CELL - 4, CELL - 4);
    } else if (i > 0 && snakeBodyImage != null) {
      imageMode(CORNER);
      image(snakeBodyImage, px + 2, py + 2, CELL - 4, CELL - 4);
    } else {
      if (i == 0) {
        fill(0, 235, 255);
        stroke(200, 255, 255);
      } else {
        fill(60, 240, 170);
        stroke(20, 150, 130);
      }
      rect(px + 3, py + 3, CELL - 6, CELL - 6, 5);
    }
  }
}

void drawEnemies() {
  rectMode(CORNER);
  for (int i = 0; i < enemyX.length; i++) {
    float px = MAP_X + enemyX[i] * CELL;
    float py = MAP_Y + enemyY[i] * CELL;
    if (enemyImage != null) {
      imageMode(CORNER);
      image(enemyImage, px + 2, py + 2, CELL - 4, CELL - 4);
    } else {
      fill(255, 70, 90);
      stroke(255, 180, 100);
      rect(px + 5, py + 5, CELL - 10, CELL - 10, 4);
    }
  }
}

void drawHUD() {
  textAlign(LEFT, CENTER);
  textFont(smallFont);
  fill(240);
  text("LIVES:", 80, 35);
  for (int i = 0; i < 3; i++) {
    if (fullHeartImage != null && i < lives) {
      imageMode(CORNER);
      image(fullHeartImage, 135 + i * 25, 23, 18, 18);
    } else if (emptyHeartImage != null) {
      imageMode(CORNER);
      image(emptyHeartImage, 135 + i * 25, 23, 18, 18);
    } else {
      fill(i < lives ? color(255, 70, 130) : color(80, 80, 100));
      text("♥", 143 + i * 25, 35);
    }
  }
  fill(240);
  text("BLOCKS: " + snakeLength, 225, 35);
  text("ALLOGENES: " + allogenesCollected + "/" + totalAllogenes + "    CHECKPOINTS: " + checkpointsCollected + "/" + totalCheckpoints, 80, 62);
}

void drawMessage(String heading, String instruction) {
  rectMode(CENTER);
  fill(5, 8, 30, 235);
  stroke(0, 230, 255);
  rect(width / 2, height / 2, 490, 150);
  textAlign(CENTER, CENTER);
  textFont(titleFont);
  fill(255, 70, 210);
  text(heading, width / 2, height / 2 - 35);
  textFont(smallFont);
  fill(230);
  text(instruction, width / 2, height / 2 + 25);
}

int countAllogenes() {
  int count = 0;
  for (int x = 0; x < COLS; x++) {
    for (int y = 0; y < ROWS; y++) {
      if (allogenes[x][y]) count++;
    }
  }
  return count;
}

int countCheckpoints() {
  int count = 0;
  for (int x = 0; x < COLS; x++) {
    for (int y = 0; y < ROWS; y++) {
      if (checkpoints[x][y]) count++;
    }
  }
  return count;
}

void drawButton(String label, float x, float y, float buttonWidth, float buttonHeight, PImage buttonImage) {
  rectMode(CENTER);
  noFill();
  stroke(0, 220, 255);
  strokeWeight(2);
  rect(x, y, buttonWidth, buttonHeight);
  if (buttonImage != null) {
    imageMode(CENTER);
    image(buttonImage, x, y, buttonWidth, buttonHeight);
  } else {
    textAlign(CENTER, CENTER);
    fill(230);
    textFont(buttonFont);
    text(label, x, y);
  }
}

void drawBackButton() {
  drawButton("BACK", 90, 580, 120, 45, null);
}

void drawCredit() {
  textAlign(LEFT, BOTTOM);
  textFont(smallFont);
  fill(180);
  text("GAME DEVELOPED BY CelineM.inc", 20, height - 20);
}

void mousePressed() {
  if (currentPage == START_PAGE) {
    if (insideButton(width / 2, 320, 250, 55)) currentPage = LEVELS_PAGE;
    else if (insideButton(width / 2, 400, 250, 55)) currentPage = ACHIEVEMENTS_PAGE;
  } else if (currentPage == ACHIEVEMENTS_PAGE) {
    if (insideButton(90, 580, 120, 45)) currentPage = START_PAGE;
  } else if (currentPage == LEVELS_PAGE) {
    if (insideButton(250, 260, 220, 65)) {
      setupVariant(1);
      currentPage = LEVEL1_PAGE;
    } else if (insideButton(500, 260, 220, 65)) {
      setupVariant(2);
      currentPage = LEVEL2_PAGE;
    } else if (insideButton(750, 260, 220, 65)) {
      setupVariant(3);
      currentPage = LEVEL3_PAGE;
    } else if (insideButton(750, 430, 260, 55)) {
      setupVariant(4);
      currentPage = CHALLENGE_PAGE;
    } else if (insideButton(90, 580, 120, 45)) {
      currentPage = START_PAGE;
    }
  } else if (currentPage == LEVEL1_PAGE || currentPage == LEVEL2_PAGE || currentPage == LEVEL3_PAGE || currentPage == CHALLENGE_PAGE) {
    if (insideButton(90, 580, 120, 45)) currentPage = LEVELS_PAGE;
  }
}

boolean insideButton(float x, float y, float buttonWidth, float buttonHeight) {
  return mouseX > x - buttonWidth / 2 && mouseX < x + buttonWidth / 2 && mouseY > y - buttonHeight / 2 && mouseY < y + buttonHeight / 2;
}

void keyPressed() {
  if ((currentPage == LEVEL1_PAGE || currentPage == LEVEL2_PAGE || currentPage == LEVEL3_PAGE || currentPage == CHALLENGE_PAGE) && !levelWon && !gameOver) {
    if ((key == 'w' || key == 'W' || keyCode == UP) && (!snakeStarted || directionY != 1)) {
      nextDirectionX = 0;
      nextDirectionY = -1;
      snakeStarted = true;
    }
    if ((key == 's' || key == 'S' || keyCode == DOWN) && (!snakeStarted || directionY != -1)) {
      nextDirectionX = 0;
      nextDirectionY = 1;
      snakeStarted = true;
    }
    if ((key == 'a' || key == 'A' || keyCode == LEFT) && (!snakeStarted || directionX != 1)) {
      nextDirectionX = -1;
      nextDirectionY = 0;
      snakeStarted = true;
    }
    if ((key == 'd' || key == 'D' || keyCode == RIGHT) && (!snakeStarted || directionX != -1)) {
      nextDirectionX = 1;
      nextDirectionY = 0;
      snakeStarted = true;
    }
  }
  if ((levelWon || gameOver) && (key == 'r' || key == 'R')) {
    setupLevel1();
  }
  if ((levelWon || gameOver) && (key == 'b' || key == 'B')) {
    currentPage = LEVELS_PAGE;
  }
}
