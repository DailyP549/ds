package com.example.agrismart

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

private val Forest = Color(0xFF176B45)
private val Leaf = Color(0xFF2E9B63)
private val Pale = Color(0xFFEAF5ED)
private val Ink = Color(0xFF18352A)
private val Muted = Color(0xFF6B7D72)

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent { AgriSmartApp() }
    }
}

data class Crop(val name: String, val area: String, val planted: String, val stage: String)
data class FarmTask(val title: String, val detail: String, val done: Boolean = false)
data class Expense(val title: String, val amount: Int, val kind: String)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AgriSmartApp() {
    var selected by remember { mutableStateOf("Home") }
    val crops = remember { mutableStateListOf(
        Crop("Rice", "2.5 acres", "10 Dec 2026", "Vegetative"),
        Crop("Tomato", "0.8 acres", "02 Dec 2026", "Flowering")
    ) }
    val tasks = remember { mutableStateListOf(
        FarmTask("Irrigate rice field", "Today · 6:00 AM"),
        FarmTask("Apply organic fertilizer", "Tomorrow · 8:00 AM"),
        FarmTask("Inspect tomato leaves", "Friday · 7:30 AM")
    ) }
    val expenses = remember { mutableStateListOf(
        Expense("Seeds", 1800, "Expense"),
        Expense("Fertilizer", 2400, "Expense"),
        Expense("Vegetable sale", 5200, "Income")
    ) }
    var showCropDialog by remember { mutableStateOf(false) }
    var showExpenseDialog by remember { mutableStateOf(false) }

    MaterialTheme(
        colorScheme = lightColorScheme(
            primary = Forest, secondary = Leaf, background = Color(0xFFF7FAF7),
            surface = Color.White, onPrimary = Color.White, onSurface = Ink
        )
    ) {
        Scaffold(
            containerColor = Color(0xFFF7FAF7),
            topBar = {
                TopAppBar(
                    title = {
                        Column {
                            Text("AgriSmart", fontWeight = FontWeight.Bold, color = Forest, fontSize = 21.sp)
                            Text("Your farm companion", color = Muted, fontSize = 11.sp)
                        }
                    },
                    actions = {
                        IconButton(onClick = { selected = "Settings" }) {
                            Icon(Icons.Default.AccountCircle, "Profile", tint = Forest)
                        }
                    },
                    colors = TopAppBarDefaults.topAppBarColors(containerColor = Color(0xFFF7FAF7))
                )
            },
            bottomBar = {
                NavigationBar(containerColor = Color.White) {
                    val tabs = listOf(
                        Triple("Home", Icons.Default.Home, "Home"),
                        Triple("Crops", Icons.Default.Spa, "Crops"),
                        Triple("Tasks", Icons.Default.CheckCircle, "Tasks"),
                        Triple("Market", Icons.Default.Storefront, "Market"),
                        Triple("More", Icons.Default.GridView, "More")
                    )
                    tabs.forEach { (label, icon, route) ->
                        NavigationBarItem(
                            selected = selected == route || (route == "More" && selected in listOf("Weather", "Disease", "Expenses", "Settings")),
                            onClick = { selected = route },
                            icon = { Icon(icon, contentDescription = label) },
                            label = { Text(label, fontSize = 10.sp) }
                        )
                    }
                }
            }
        ) { padding ->
            Box(Modifier.fillMaxSize().padding(padding)) {
                when (selected) {
                    "Home" -> HomeScreen(
                        crops.size, tasks.count { !it.done }, onNavigate = { selected = it }
                    )
                    "Crops" -> CropsScreen(crops, onAdd = { showCropDialog = true })
                    "Tasks" -> TasksScreen(tasks)
                    "Market" -> MarketScreen()
                    "Weather" -> WeatherScreen()
                    "Disease" -> DiseaseScreen()
                    "Expenses" -> ExpensesScreen(expenses, onAdd = { showExpenseDialog = true })
                    "Settings" -> SettingsScreen()
                    else -> MoreScreen(onNavigate = { selected = it })
                }
            }
        }

        if (showCropDialog) {
            AddCropDialog(
                onDismiss = { showCropDialog = false },
                onSave = { name, area, date ->
                    crops.add(Crop(name, area, date, "Newly planted"))
                    showCropDialog = false
                }
            )
        }
        if (showExpenseDialog) {
            AddExpenseDialog(
                onDismiss = { showExpenseDialog = false },
                onSave = { title, amount, kind ->
                    expenses.add(0, Expense(title, amount, kind))
                    showExpenseDialog = false
                }
            )
        }
    }
}

@Composable
fun HomeScreen(cropCount: Int, pending: Int, onNavigate: (String) -> Unit) {
    LazyColumn(contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(14.dp)) {
        item {
            Box(Modifier.fillMaxWidth().background(Forest, RoundedCornerShape(22.dp)).padding(18.dp)) {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Text("Good day, Farmer! 🌱", color = Color.White, fontSize = 22.sp, fontWeight = FontWeight.Bold)
                    Text("Small steps today, a healthier harvest tomorrow.", color = Color(0xFFD8F1E1), fontSize = 13.sp)
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        MiniStat("$cropCount", "Active crops")
                        MiniStat("$pending", "Pending tasks")
                    }
                }
            }
        }
        item { SectionTitle("Farm snapshot") }
        item {
            Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                InfoCard("Weather", "29°C", "Partly cloudy", Icons.Default.WbCloudy, Modifier.weight(1f)) { onNavigate("Weather") }
                InfoCard("Rain chance", "20%", "Today", Icons.Default.WaterDrop, Modifier.weight(1f)) { onNavigate("Weather") }
            }
        }
        item { SectionTitle("Quick actions") }
        item {
            Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    ActionTile("My crops", Icons.Default.Spa, Modifier.weight(1f)) { onNavigate("Crops") }
                    ActionTile("Tasks", Icons.Default.TaskAlt, Modifier.weight(1f)) { onNavigate("Tasks") }
                }
                Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    ActionTile("Disease help", Icons.Default.Biotech, Modifier.weight(1f)) { onNavigate("Disease") }
                    ActionTile("Expenses", Icons.Default.AccountBalanceWallet, Modifier.weight(1f)) { onNavigate("Expenses") }
                }
            }
        }
        item { SectionTitle("Today's farming tip") }
        item {
            Card(colors = CardDefaults.cardColors(containerColor = Pale), shape = RoundedCornerShape(16.dp)) {
                Row(Modifier.padding(16.dp), verticalAlignment = Alignment.Top) {
                    Icon(Icons.Default.Lightbulb, null, tint = Forest)
                    Spacer(Modifier.width(10.dp))
                    Text("Check the underside of leaves regularly. Early detection can help prevent pests and diseases from spreading.", color = Ink, fontSize = 13.sp)
                }
            }
        }
    }
}

@Composable
fun MiniStat(value: String, label: String) {
    Column(Modifier.padding(top = 8.dp, end = 18.dp)) {
        Text(value, color = Color.White, fontWeight = FontWeight.Bold, fontSize = 20.sp)
        Text(label, color = Color(0xFFD8F1E1), fontSize = 11.sp)
    }
}

@Composable
fun SectionTitle(title: String) {
    Text(title, fontWeight = FontWeight.Bold, color = Ink, fontSize = 17.sp)
}

@Composable
fun InfoCard(title: String, value: String, sub: String, icon: ImageVector, modifier: Modifier, onClick: () -> Unit) {
    Card(modifier.clickable { onClick() }, shape = RoundedCornerShape(16.dp), colors = CardDefaults.cardColors(containerColor = Color.White)) {
        Column(Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(5.dp)) {
            Icon(icon, null, tint = Leaf)
            Text(title, color = Muted, fontSize = 12.sp)
            Text(value, color = Ink, fontWeight = FontWeight.Bold, fontSize = 21.sp)
            Text(sub, color = Muted, fontSize = 11.sp)
        }
    }
}

@Composable
fun ActionTile(title: String, icon: ImageVector, modifier: Modifier, onClick: () -> Unit) {
    Card(modifier.clickable { onClick() }, shape = RoundedCornerShape(15.dp), colors = CardDefaults.cardColors(containerColor = Color.White)) {
        Row(Modifier.fillMaxWidth().padding(15.dp), verticalAlignment = Alignment.CenterVertically) {
            Box(Modifier.size(38.dp).background(Pale, CircleShape), contentAlignment = Alignment.Center) {
                Icon(icon, null, tint = Forest)
            }
            Spacer(Modifier.width(10.dp))
            Text(title, color = Ink, fontWeight = FontWeight.SemiBold, fontSize = 13.sp)
        }
    }
}

@Composable
fun CropsScreen(crops: List<Crop>, onAdd: () -> Unit) {
    Column(Modifier.fillMaxSize().padding(16.dp)) {
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
            SectionTitle("My crops")
            Button(onClick = onAdd, shape = RoundedCornerShape(12.dp)) { Icon(Icons.Default.Add, null); Text("Add crop") }
        }
        Spacer(Modifier.height(14.dp))
        if (crops.isEmpty()) EmptyState("No crops added yet", "Add your first crop to start tracking.")
        else LazyColumn(verticalArrangement = Arrangement.spacedBy(10.dp)) {
            items(crops) { crop ->
                Card(shape = RoundedCornerShape(16.dp), colors = CardDefaults.cardColors(containerColor = Color.White)) {
                    Column(Modifier.fillMaxWidth().padding(16.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Icon(Icons.Default.Spa, null, tint = Forest)
                            Spacer(Modifier.width(8.dp))
                            Text(crop.name, fontWeight = FontWeight.Bold, fontSize = 17.sp, color = Ink)
                            Spacer(Modifier.weight(1f))
                            AssistChip(onClick = {}, label = { Text(crop.stage, fontSize = 10.sp) })
                        }
                        Text("Area: ${crop.area}", color = Muted, fontSize = 13.sp)
                        Text("Planted: ${crop.planted}", color = Muted, fontSize = 13.sp)
                    }
                }
            }
        }
    }
}

@Composable
fun TasksScreen(tasks: MutableList<FarmTask>) {
    Column(Modifier.fillMaxSize().padding(16.dp)) {
        SectionTitle("Farm tasks")
        Text("Tap a task when it is completed.", color = Muted, fontSize = 12.sp)
        Spacer(Modifier.height(12.dp))
        tasks.forEachIndexed { index, task ->
            Card(Modifier.fillMaxWidth().padding(bottom = 9.dp), shape = RoundedCornerShape(14.dp), colors = CardDefaults.cardColors(containerColor = Color.White)) {
                Row(Modifier.fillMaxWidth().clickable { tasks[index] = task.copy(done = !task.done) }.padding(14.dp), verticalAlignment = Alignment.CenterVertically) {
                    Checkbox(checked = task.done, onCheckedChange = { tasks[index] = task.copy(done = it) }, colors = CheckboxDefaults.colors(checkedColor = Forest))
                    Column(Modifier.weight(1f)) {
                        Text(task.title, fontWeight = FontWeight.SemiBold, color = if (task.done) Muted else Ink)
                        Text(task.detail, color = Muted, fontSize = 11.sp)
                    }
                    if (task.done) Icon(Icons.Default.CheckCircle, null, tint = Leaf)
                }
            }
        }
    }
}

@Composable
fun WeatherScreen() {
    Column(Modifier.fillMaxSize().padding(16.dp), verticalArrangement = Arrangement.spacedBy(14.dp)) {
        SectionTitle("Weather")
        Card(shape = RoundedCornerShape(20.dp), colors = CardDefaults.cardColors(containerColor = Forest)) {
            Column(Modifier.fillMaxWidth().padding(22.dp), horizontalAlignment = Alignment.CenterHorizontally) {
                Icon(Icons.Default.WbCloudy, null, tint = Color.White, modifier = Modifier.size(48.dp))
                Text("29°C", color = Color.White, fontSize = 40.sp, fontWeight = FontWeight.Bold)
                Text("Partly cloudy · Sample conditions", color = Color(0xFFD8F1E1))
                Text("Chennai region", color = Color(0xFFD8F1E1), fontSize = 12.sp)
            }
        }
        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            WeatherMetric("Humidity", "68%", Icons.Default.WaterDrop, Modifier.weight(1f))
            WeatherMetric("Wind", "12 km/h", Icons.Default.Air, Modifier.weight(1f))
        }
        WeatherMetric("Rain probability", "20% today", Icons.Default.Umbrella, Modifier.fillMaxWidth())
        Text("Farming note: These are demonstration values, not a live forecast. Check a local weather service before irrigation or spraying.", color = Muted, fontSize = 12.sp)
    }
}

@Composable
fun WeatherMetric(label: String, value: String, icon: ImageVector, modifier: Modifier) {
    Card(modifier, shape = RoundedCornerShape(15.dp), colors = CardDefaults.cardColors(containerColor = Color.White)) {
        Row(Modifier.padding(15.dp), verticalAlignment = Alignment.CenterVertically) {
            Icon(icon, null, tint = Leaf)
            Spacer(Modifier.width(10.dp))
            Column {
                Text(label, color = Muted, fontSize = 11.sp)
                Text(value, color = Ink, fontWeight = FontWeight.Bold)
            }
        }
    }
}

@Composable
fun MarketScreen() {
    val prices = listOf("Paddy" to "₹2,300 / quintal", "Tomato" to "₹1,800 / quintal", "Groundnut" to "₹6,200 / quintal", "Onion" to "₹2,100 / quintal")
    Column(Modifier.fillMaxSize().padding(16.dp)) {
        SectionTitle("Market prices")
        Text("Illustrative prices · verify with your local mandi", color = Muted, fontSize = 12.sp)
        Spacer(Modifier.height(14.dp))
        prices.forEach { (crop, price) ->
            Card(Modifier.fillMaxWidth().padding(bottom = 9.dp), shape = RoundedCornerShape(14.dp), colors = CardDefaults.cardColors(containerColor = Color.White)) {
                Row(Modifier.fillMaxWidth().padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
                    Icon(Icons.Default.TrendingUp, null, tint = Leaf)
                    Spacer(Modifier.width(12.dp))
                    Text(crop, color = Ink, fontWeight = FontWeight.SemiBold, modifier = Modifier.weight(1f))
                    Text(price, color = Forest, fontWeight = FontWeight.Bold, fontSize = 13.sp)
                }
            }
        }
    }
}

@Composable
fun DiseaseScreen() {
    var crop by remember { mutableStateOf("Rice") }
    var symptoms by remember { mutableStateOf("") }
    var result by remember { mutableStateOf(false) }
    Column(Modifier.fillMaxSize().padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
        SectionTitle("Crop health assistant")
        Text("Describe what you see on the plant. This starter version gives general guidance, not an AI diagnosis.", color = Muted, fontSize = 12.sp)
        Text("Crop", fontWeight = FontWeight.SemiBold, color = Ink)
        var expanded by remember { mutableStateOf(false) }
        ExposedDropdownMenuBox(expanded = expanded, onExpandedChange = { expanded = !expanded }) {
            OutlinedTextField(crop, { crop = it }, readOnly = true, modifier = Modifier.menuAnchor().fillMaxWidth(), label = { Text("Select crop") }, trailingIcon = { ExposedDropdownMenuDefaults.TrailingIcon(expanded) })
            ExposedDropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
                listOf("Rice", "Tomato", "Groundnut", "Cotton", "Other").forEach { option ->
                    DropdownMenuItem(text = { Text(option) }, onClick = { crop = option; expanded = false })
                }
            }
        }
        OutlinedTextField(symptoms, { symptoms = it; result = false }, modifier = Modifier.fillMaxWidth(), minLines = 4, label = { Text("Describe symptoms") }, placeholder = { Text("Example: yellow spots on older leaves...") })
        Button(onClick = { result = symptoms.isNotBlank() }, modifier = Modifier.fillMaxWidth()) { Icon(Icons.Default.Search, null); Text("Get basic guidance") }
        if (result) {
            Card(colors = CardDefaults.cardColors(containerColor = Pale), shape = RoundedCornerShape(14.dp)) {
                Column(Modifier.padding(15.dp)) {
                    Text("Suggested next steps", fontWeight = FontWeight.Bold, color = Forest)
                    Text("• Check affected and healthy plants for comparison.\n• Look for pests on both sides of leaves.\n• Avoid applying chemicals until the cause is confirmed.\n• Ask a local agricultural extension officer for a diagnosis.", color = Ink, fontSize = 13.sp)
                }
            }
        }
        Text("For serious or spreading symptoms, consult a qualified agronomist. Do not rely on this screen for pesticide decisions.", color = Muted, fontSize = 11.sp)
    }
}

@Composable
fun ExpensesScreen(expenses: List<Expense>, onAdd: () -> Unit) {
    val income = expenses.filter { it.kind == "Income" }.sumOf { it.amount }
    val cost = expenses.filter { it.kind == "Expense" }.sumOf { it.amount }
    Column(Modifier.fillMaxSize().padding(16.dp)) {
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
            SectionTitle("Farm finances")
            Button(onClick = onAdd) { Icon(Icons.Default.Add, null); Text("Add") }
        }
        Spacer(Modifier.height(12.dp))
        Row(horizontalArrangement = Arrangement.spacedBy(9.dp)) {
            FinanceCard("Income", "₹$income", Modifier.weight(1f))
            FinanceCard("Expenses", "₹$cost", Modifier.weight(1f))
        }
        Spacer(Modifier.height(16.dp))
        SectionTitle("Transactions")
        Spacer(Modifier.height(8.dp))
        LazyColumn {
            items(expenses) { entry ->
                Card(Modifier.fillMaxWidth().padding(bottom = 8.dp), shape = RoundedCornerShape(13.dp), colors = CardDefaults.cardColors(containerColor = Color.White)) {
                    Row(Modifier.padding(14.dp), verticalAlignment = Alignment.CenterVertically) {
                        Icon(if (entry.kind == "Income") Icons.Default.ArrowDownward else Icons.Default.ArrowUpward, null, tint = if (entry.kind == "Income") Leaf else Color(0xFFB56B38))
                        Spacer(Modifier.width(10.dp))
                        Text(entry.title, Modifier.weight(1f), color = Ink, fontWeight = FontWeight.SemiBold)
                        Text("${if (entry.kind == "Income") "+" else "−"}₹${entry.amount}", color = Ink, fontWeight = FontWeight.Bold)
                    }
                }
            }
        }
    }
}

@Composable
fun FinanceCard(title: String, amount: String, modifier: Modifier) {
    Card(modifier, shape = RoundedCornerShape(15.dp), colors = CardDefaults.cardColors(containerColor = Pale)) {
        Column(Modifier.padding(14.dp)) {
            Text(title, color = Muted, fontSize = 12.sp)
            Text(amount, color = Forest, fontWeight = FontWeight.Bold, fontSize = 20.sp)
        }
    }
}

@Composable
fun MoreScreen(onNavigate: (String) -> Unit) {
    Column(Modifier.fillMaxSize().padding(16.dp)) {
        SectionTitle("More tools")
        Spacer(Modifier.height(12.dp))
        listOf(
            Triple("Weather", Icons.Default.WbSunny, "Weather information"),
            Triple("Disease", Icons.Default.Biotech, "Crop health guidance"),
            Triple("Expenses", Icons.Default.AccountBalanceWallet, "Income and spending"),
            Triple("Settings", Icons.Default.Settings, "Profile and preferences")
        ).forEach { (name, icon, description) ->
            Card(Modifier.fillMaxWidth().padding(bottom = 9.dp).clickable { onNavigate(name) }, shape = RoundedCornerShape(14.dp), colors = CardDefaults.cardColors(containerColor = Color.White)) {
                Row(Modifier.padding(15.dp), verticalAlignment = Alignment.CenterVertically) {
                    Icon(icon, null, tint = Forest)
                    Spacer(Modifier.width(12.dp))
                    Column(Modifier.weight(1f)) {
                        Text(name, fontWeight = FontWeight.SemiBold, color = Ink)
                        Text(description, color = Muted, fontSize = 11.sp)
                    }
                    Icon(Icons.Default.ChevronRight, null, tint = Muted)
                }
            }
        }
    }
}

@Composable
fun SettingsScreen() {
    Column(Modifier.fillMaxSize().padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
        SectionTitle("Settings")
        Card(shape = RoundedCornerShape(16.dp), colors = CardDefaults.cardColors(containerColor = Color.White)) {
            Column(Modifier.padding(16.dp)) {
                Text("Farmer profile", fontWeight = FontWeight.Bold, color = Ink)
                Text("Name: Farm Owner", color = Muted)
                Text("Location: Chennai region", color = Muted)
                Text("Language: English", color = Muted)
            }
        }
        Text("AgriSmart version 1.0", color = Muted, fontSize = 12.sp)
        Text("Demo profile details can be customized when account and cloud services are connected.", color = Muted, fontSize = 12.sp)
    }
}

@Composable
fun EmptyState(title: String, description: String) {
    Column(Modifier.fillMaxWidth().padding(30.dp), horizontalAlignment = Alignment.CenterHorizontally) {
        Icon(Icons.Default.Spa, null, tint = Leaf, modifier = Modifier.size(42.dp))
        Text(title, fontWeight = FontWeight.Bold, color = Ink)
        Text(description, color = Muted, fontSize = 12.sp)
    }
}

@Composable
fun AddCropDialog(onDismiss: () -> Unit, onSave: (String, String, String) -> Unit) {
    var name by remember { mutableStateOf("") }
    var area by remember { mutableStateOf("") }
    var date by remember { mutableStateOf("") }
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text("Add crop") },
        text = {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                OutlinedTextField(name, { name = it }, label = { Text("Crop name") }, singleLine = true)
                OutlinedTextField(area, { area = it }, label = { Text("Area (e.g. 1 acre)") }, singleLine = true)
                OutlinedTextField(date, { date = it }, label = { Text("Planting date") }, placeholder = { Text("DD MMM YYYY") }, singleLine = true)
            }
        },
        confirmButton = { TextButton(onClick = { if (name.isNotBlank() && area.isNotBlank()) onSave(name.trim(), area.trim(), date.ifBlank { "Not specified" }) }) { Text("Save") } },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Cancel") } }
    )
}

@Composable
fun AddExpenseDialog(onDismiss: () -> Unit, onSave: (String, Int, String) -> Unit) {
    var title by remember { mutableStateOf("") }
    var amount by remember { mutableStateOf("") }
    var kind by remember { mutableStateOf("Expense") }
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text("Add transaction") },
        text = {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                OutlinedTextField(title, { title = it }, label = { Text("Description") }, singleLine = true)
                OutlinedTextField(amount, { amount = it.filter(Char::isDigit) }, label = { Text("Amount (₹)") }, singleLine = true)
                Row(verticalAlignment = Alignment.CenterVertically) {
                    FilterChip(selected = kind == "Expense", onClick = { kind = "Expense" }, label = { Text("Expense") })
                    Spacer(Modifier.width(8.dp))
                    FilterChip(selected = kind == "Income", onClick = { kind = "Income" }, label = { Text("Income") })
                }
            }
        },
        confirmButton = { TextButton(onClick = { val value = amount.toIntOrNull(); if (title.isNotBlank() && value != null && value > 0) onSave(title.trim(), value, kind) }) { Text("Save") } },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Cancel") } }
    )
}
