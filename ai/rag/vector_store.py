class VectorStore:
    def __init__(self):
        self.vectors = []
    def add(self, vec, meta=None):
        self.vectors.append((vec, meta))
    def search(self, qvec, k=4):
        return []
