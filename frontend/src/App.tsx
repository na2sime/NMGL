function App() {
  return (
    <div className="min-h-screen bg-gray-50">
      <header className="bg-white shadow">
        <div className="max-w-7xl mx-auto py-6 px-4 sm:px-6 lg:px-8">
          <h1 className="text-3xl font-bold text-gray-900">
            NMGL - No More Gamers Lie
          </h1>
          <p className="mt-2 text-sm text-gray-600">
            Building the world's first open dataset for cheat detection
          </p>
        </div>
      </header>

      <main className="max-w-7xl mx-auto py-6 sm:px-6 lg:px-8">
        <div className="px-4 py-6 sm:px-0">
          <div className="border-4 border-dashed border-gray-200 rounded-lg h-96 flex items-center justify-center">
            <div className="text-center">
              <h2 className="text-2xl font-semibold text-gray-700 mb-4">
                🎮 Welcome to NMGL
              </h2>
              <p className="text-gray-600 mb-6">
                Frontend is ready! Start building the features.
              </p>
              <div className="space-x-4">
                <button className="bg-blue-600 hover:bg-blue-700 text-white font-medium py-2 px-4 rounded">
                  Upload Clip
                </button>
                <button className="bg-gray-600 hover:bg-gray-700 text-white font-medium py-2 px-4 rounded">
                  Browse Gallery
                </button>
              </div>
            </div>
          </div>
        </div>
      </main>
    </div>
  )
}

export default App
