import 'package:flutter/material.dart';

import '../theme.dart';
import 'accordion.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static String routeName = 'HelpScreen';
  static String routePath = '/helpScreen';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: offWhite,
      appBar: AppBar(
        backgroundColor: offWhite,
        elevation: 0,
        foregroundColor: Colors.black,
        title: const Text(
          'Smart Pantry Help',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Find help using the Smart Pantry application.',
              style: TextStyle(fontSize: 16, color: Colors.black),
            ),
            SizedBox(height: 28),

            Text(
              'How can we help?',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 20),

            AccordionWidget(
              question: 'Getting Started',
              answer:
                  'Smart Pantry helps you keep track of food in your pantry and plan meals using items you already have.\n\n'
                  'Using Smart Pantry:\n'
                  '1. Log in to your Smart Pantry account.\n'
                  '2. View your pantry inventory from the home page.\n'
                  '3. Add food manually or use the barcode scanner.\n'
                  '4. Use your pantry items to find recipe suggestions.\n'
                  '5. Plan meals and create grocery lists as needed.\n',
            ),

            AccordionWidget(
              question: 'Managing Your Pantry',
              answer:
                  'Your pantry keeps track of the food items you currently have available.\n\n'
                  'Adding an Item:\n'
                  '1. Open your pantry.\n'
                  '2. Select the option to add a new item.\n'
                  '3. Enter the item information.\n'
                  '4. Add an expiration date when applicable.\n'
                  '5. Save the item to your pantry.\n\n'
                  'Expiration Dates:\n'
                  'Add an expiration date when saving a pantry item so Smart Pantry can help you keep track of food that should be used soon.\n\n'
                  'Editing or Removing an Item:\n'
                  'Select an existing pantry item to update its information or remove it from your pantry.',
            ),

            AccordionWidget(
              question: 'Scanning a Barcode',
              answer:
                  'The barcode scanner allows you to quickly identify packaged food items using your device camera.\n\n'
                  'Scanning an Item:\n'
                  '1. Open the barcode scanner.\n'
                  '2. Allow Smart Pantry to access your camera if prompted.\n'
                  '3. Position the product barcode inside the camera view.\n'
                  '4. Wait for Smart Pantry to recognize the barcode.\n'
                  '5. Review the product information before adding it to your pantry.\n\n'
                  'If a barcode cannot be recognized, you can enter the item manually.',
            ),

            AccordionWidget(
              question: 'Finding Recipes',
              answer:
                  'Smart Pantry can suggest recipes based on the ingredients currently available in your pantry.\n\n'
                  'Viewing Recipe Suggestions:\n'
                  '1. Make sure your pantry contains the items you currently have available.\n'
                  '2. Open the Recipes section.\n'
                  '3. View recipe suggestions based on your pantry ingredients.\n'
                  '4. Select a recipe to view its ingredients, preparation steps, and other details.\n\n'
                  'Saving a Recipe:\n'
                  'Save recipes you would like to view again or use when planning meals.',
            ),

            AccordionWidget(
              question: 'Meal Planning and Grocery Lists',
              answer:
                  'Use the meal planner to organize meals for the week and create a grocery list for ingredients you still need.\n\n'
                  'Planning Meals:\n'
                  '1. Open the Meal Planner.\n'
                  '2. Select a day of the week.\n'
                  '3. Choose a recipe for that day.\n'
                  '4. Add additional meals to complete your weekly plan.\n'
                  '5. Edit or remove planned meals when needed.\n\n'
                  'Creating a Grocery List:\n'
                  '1. Complete or update your weekly meal plan.\n'
                  '2. Open the Grocery List section.\n'
                  '3. Generate a list of ingredients that are not already available in your pantry.\n'
                  '4. Review the list and make changes if needed.\n'
                  '5. Mark items as completed while shopping.',
            ),

            AccordionWidget(
              question: 'Account and Settings',
              answer:
                  'Use the Account and Settings section to manage your Smart Pantry account information.\n\n'
                  'Updating Your Account:\n'
                  '1. Open Account and Settings.\n'
                  '2. Review your current account information.\n'
                  '3. Update any information that needs to be changed.\n'
                  '4. Save your changes.\n\n'
                  'Changing Your Password:\n'
                  '1. Open Account and Settings.\n'
                  '2. Select the option to change your password.\n'
                  '3. Enter the required password information.\n'
                  '4. Save your new password.\n\n'
                  'Deleting Your Account:\n'
                  'If you no longer want to use Smart Pantry, you can delete your account from the Account and Settings section.',
            ),
          ],
        ),
      ),
    );
  }
}
