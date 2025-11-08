import requests, json, sqlite3, sys, os
from PySide6.QtWidgets import QApplication
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtCore import QObject, Slot, Signal, Property, QUrl, QTimer

conn = sqlite3.connect('movies.db')
cur = conn.cursor()

class MainApp(QObject):
    
    searchResultChanged = Signal(str)
    posterUrlChanged = Signal(str)  # Renamed for clarity
    navigateToDetail = Signal(str, str, str)  # title, overview, poster_url
    movieListChanged = Signal()
    #navigateBack = Signal()
    
    def __init__(self, context, parent=None):
        super(MainApp, self).__init__()
        self.context = context
        self.win = parent
        self._search_result = ""
        self._poster_url = ""  # Store the current poster URL
        self._current_movie = None  # Store the current movie data
        self._movie_list = []
        self._navigating = False  # Flag to prevent multiple navigations
    
    @Slot(str)
    def search_movie(self, query):
        print(f"Searching for movie: {query}")
        movie = query.strip().replace(" ", "%20")

        url = f"https://api.themoviedb.org/3/search/movie?query={movie}&include_adult=false&language=en-US&page=1"

        headers = {
            "accept": "application/json",
            "Authorization": "Bearer eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiI5Y2M4ZjE5MzUwOTY3NWE0OGM3MGU1Y2ZlMmQ4OWQ5ZCIsIm5iZiI6MTc2MjE4Nzg2Ni44MzUsInN1YiI6IjY5MDhkYTVhYTYwMTRhNWYzMDJmZWVhMiIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.9JfFckF29NQOta6Fkk8htaAdTjfDyQmpmuLYUwXmB44"
        }

        try:
            response = requests.get(url, headers=headers)
            json_data = response.json()
            
            # ADD THIS - Store the first movie result
            print(json_data['results'][0])
            if json_data.get('results') and len(json_data['results']) > 0:
                self._movie_list = []
                
                for movie in json_data['results']:
                    movie_item = {
                        'title': movie.get('title', 'Unknown'),
                        'original_title': movie.get('original_title', 'Unknown'),
                        'release_date': movie.get('release_date', 'Unknown'),
                        'overview': movie.get('overview', 'No overview available'),
                        'poster_path': f"https://image.tmdb.org/t/p/w500{movie.get('poster_path', '')}" if movie.get('poster_path') else "",
                        'vote_average': movie.get('vote_average', 0),
                        'id': movie.get('id', 0),
                        'director': 'Not Available'  # Placeholder, requires additional API call to fetch director
                    }
                    self._movie_list.append(movie_item)
                    
                # Store first movie as current
                if len(self._movie_list) > 0:
                    self._current_movie = json_data['results'][0]
                    print(f"Found {len(self._movie_list)} movies")
                
                self.movieListChanged.emit()
            else:
                self._movie_list = []
                self._current_movie = None
                self.movieListChanged.emit()
                self._current_movie = json_data['results'][0]
                print(f"Stored movie: {self._current_movie.get('title')}")
           
            
            # Update search results
            formatted_response = self.format(json_data)
            self._search_result = formatted_response
            self.searchResultChanged.emit(self._search_result)
            
            # Update poster image
            self.set_image(json_data)
            
        except Exception as e:
            print(f"Error searching movie: {e}")
            self._search_result = f"Error: {str(e)}"
            self.searchResultChanged.emit(self._search_result)
            self._current_movie = None  # Clear on error
    
    def get_director(self, movie_id):
        url = "https://api.themoviedb.org/3/credit/credit_id"

        headers = {
            "accept": "application/json",
            "Authorization": "Bearer eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiI5Y2M4ZjE5MzUwOTY3NWE0OGM3MGU1Y2ZlMmQ4OWQ5ZCIsIm5iZiI6MTc2MjE4Nzg2Ni44MzUsInN1YiI6IjY5MDhkYTVhYTYwMTRhNWYzMDJmZWVhMiIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.9JfFckF29NQOta6Fkk8htaAdTjfDyQmpmuLYUwXmB44"
        }

        response = requests.get(url, headers=headers)
        
    
    @Property(list, notify=movieListChanged)
    def movieList(self):
        return self._movie_list
    
    @Slot(int)
    def select_movie(self, index):
        """Called when user clicks on a movie in the list"""
        if self._navigating:  # Prevent double clicks
            return
            
        if 0 <= index < len(self._movie_list):
            self._navigating = True
            movie = self._movie_list[index]
            print(f"Selected movie: {movie['title']}")
            self.navigateToDetail.emit(
                movie['title'],
                movie['overview'],
                movie['poster_path']
            )
            # Reset flag after a short delay
            QTimer.singleShot(500, lambda: setattr(self, '_navigating', False))
    
    def set_image(self, json_data):
        """Internal method to set the poster image URL"""
        if json_data.get('results') and len(json_data['results']) > 0:
            poster_path = json_data['results'][0].get('poster_path', '')
            if poster_path:
                # Build the complete URL fresh each time
                self._poster_url = f"https://image.tmdb.org/t/p/w500{poster_path}"
                print(f"Image URL: {self._poster_url}")
                self.posterUrlChanged.emit(self._poster_url)
            else:
                print("No poster path found")
                self._poster_url = ""
                self.posterUrlChanged.emit(self._poster_url)
        else:
            print("No results found")
            self._poster_url = ""
            self.posterUrlChanged.emit(self._poster_url)
    
    def format(self, json_data):
        """Format search results as text"""
        result = ""
        if 'results' in json_data:
            for i, movie in enumerate(json_data['results']):
                title = movie.get('original_title', 'Unknown')
                release = movie.get('release_date', 'Unknown')
                result += f"{i}: {title} - {release}\n"
        return result if result else "No results found"

    # Property for search results
    @Property(str, notify=searchResultChanged)
    def searchResult(self):
        return self._search_result
    
    @searchResult.setter
    def searchResult(self, value):
        if self._search_result != value:
            self._search_result = value
            self.searchResultChanged.emit(value)
    
    # Property for poster URL
    @Property(str, notify=posterUrlChanged)
    def posterUrl(self):
        return self._poster_url
    
    @posterUrl.setter
    def posterUrl(self, value):
        if self._poster_url != value:
            self._poster_url = value
            self.posterUrlChanged.emit(value)
    @Slot()
    def poster_clicked(self):
        print('Poster clicked!')
        if self._current_movie:
            title = self._current_movie.get('title', 'Unknown')
            overview = self._current_movie.get('overview', 'No overview available')
            poster_url = self._poster_url
            
            print(f"Navigating to detail page for: {title}")
            # Emit signal with movie details
            self.navigateToDetail.emit(title, overview, poster_url)
        else:
            print("No movie data available - search for a movie first")
            
    # @Slot()
    # def navigate_back(self):
    #     """Handle back navigation"""
    #     print("Navigate back requested")
    #     self.navigateBack.emit()

def create_db():
    cur.execute('''CREATE TABLE IF NOT EXISTS Movies (
        id INTEGER PRIMARY KEY,
        title TEXT,
        release_date TEXT,
        overview TEXT
    )''')
    conn.commit()
    print("Database and table created (if not exist).")
    
@Slot(dict)
def update_db(movie):
    cur.execute('''INSERT INTO Movies (id, title, release_date, overview)
                    VALUES(?, ?, ?, ?)''', 
                (movie['id'], movie['original_title'], movie['release_date'], movie['overview']))
    conn.commit()
    print(f"Inserted {movie['original_title']} into database.")

if __name__ == "__main__":
    create_db()
    app = QApplication(sys.argv)
    engine = QQmlApplicationEngine()
    context = engine.rootContext()
    
    
    script_dir = os.path.dirname(os.path.abspath(__file__))
    parent_dir = os.path.dirname(script_dir)
    
    # Add the parent directory that contains StalePopcorn2Content
    engine.addImportPath(parent_dir)
    
    # Debug prints
    qmldir_path = os.path.join(parent_dir, 'StalePopcorn2Content', 'qmldir')
    qml_file = os.path.join(parent_dir, 'StalePopcorn2Content', 'App.qml')
    
    print(f"Script directory: {script_dir}")
    print(f"Parent directory: {parent_dir}")
    print(f"qmldir exists: {os.path.exists(qmldir_path)}")
    print(f"QML file exists: {os.path.exists(qml_file)}")
    print(f"Import paths: {engine.importPathList()}")
    
    # Set context property BEFORE loading QML
    py_mainapp = MainApp(context, None)
    context.setContextProperty("py_mainapp", py_mainapp)
    
    # Load QML
    print(f"Loading QML from: {qml_file}")
    engine.load(QUrl.fromLocalFile(qml_file))
    
    # Check if QML loaded successfully
    if not engine.rootObjects():
        print("Error: Failed to load QML file")
        sys.exit(-1)
    
    win = engine.rootObjects()[0]
    py_mainapp.win = win  # Update the window reference
    
    win.show()
    
    sys.exit(app.exec_())