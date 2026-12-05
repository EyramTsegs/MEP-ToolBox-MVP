/// Planning examples only; not code minima or occupancy classifications.
const spaceCatalog = <String,List<String>>{
 'Residential':['Entrance foyer','Living room','Family lounge','Dining room','Bedroom','Master bedroom','Children’s bedroom','Guest bedroom','Kitchen','Kitchen worktop','Pantry','Bathroom','Vanity and mirror','Guest WC','Walk-in wardrobe','Dressing room','Study / home office','Laundry','Store room','Corridor','Staircase','Landing','Garage','Balcony','Veranda','Terrace','Home gym','Home cinema','Prayer room','Utility room','Outdoor walkway','Driveway','Carport','Security lighting'],
 'Commercial':['Reception','Office','Open-plan office','Meeting room','Shop','Supermarket','Sales floor','Server room','Toilet','Corridor','Staircase','Store room','Car park'],
 'Hospitality':['Hotel lobby','Guest bedroom','Restaurant','Lounge','Commercial kitchen','Bar','Laundry','Banquet hall','Toilet','Corridor','Store room'],
 'Healthcare':['Reception','Waiting room','Consulting room','Ward','Treatment room','Operating theatre','Laboratory','Pharmacy','Isolation room','Toilet','Corridor'],
 'Educational':['Classroom','Lecture hall','Library','Laboratory','Computer lab','Staff office','Workshop','Canteen','Toilet','Corridor'],
 'Industrial':['Factory floor','Workshop','Warehouse','Loading bay','Plant room','Electrical room','Control room','Store room','Toilet'],
 'Religious':['Worship hall','Prayer room','Choir area','Office','Meeting room','Toilet'],
 'Recreational':['Gym','Cinema','Auditorium','Changing room','Sports hall','Pool area','Toilet'],
 'Outdoor':['Outdoor walkway','Driveway','Carport','Security lighting','Car park','Garden','Terrace'],
 'Custom':[],
};
const illustrativeLux = <String,double>{
 'Entrance foyer':150,'Living room':150,'Family lounge':150,'Dining room':200,
 'Bedroom':150,'Master bedroom':150,'Children’s bedroom':150,'Guest bedroom':150,
 'Kitchen':300,'Kitchen worktop':500,'Pantry':150,'Bathroom':200,'Vanity and mirror':300,
 'Guest WC':150,'Walk-in wardrobe':200,'Dressing room':300,'Study / home office':500,
 'Laundry':300,'Store room':100,'Corridor':100,'Staircase':150,'Landing':100,
 'Garage':150,'Balcony':100,'Veranda':100,'Terrace':100,'Home gym':300,'Home cinema':50,
 'Prayer room':150,'Utility room':200,'Outdoor walkway':20,'Driveway':30,'Carport':75,
 'Security lighting':50,'Office':500,'Shop':300,'Warehouse':200,
};
String? nominalCoolingHp(int btu) => const {9000:'1',12000:'1.5',18000:'2',24000:'2.5',30000:'3',36000:'4',48000:'5'}[btu];
