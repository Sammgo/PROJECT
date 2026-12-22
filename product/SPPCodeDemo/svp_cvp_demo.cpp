#include <iostream>
#include <vector>
#include <cmath>
#include <algorithm>
#include <iomanip>

using namespace std;

// Simple 2D vector operations
struct Vector2D {
    double x, y;

    Vector2D(double x = 0, double y = 0) : x(x), y(y) {}

    Vector2D operator+(const Vector2D& v) const {
        return Vector2D(x + v.x, y + v.y);
    }

    Vector2D operator-(const Vector2D& v) const {
        return Vector2D(x - v.x, y - v.y);
    }

    Vector2D operator*(double scalar) const {
        return Vector2D(x * scalar, y * scalar);
    }

    double length() const {
        return sqrt(x * x + y * y);
    }

    void print() const {
        cout << "(" << fixed << setprecision(2) << x << ", " << y << ")";
    }
};

// Generate lattice vector from basis
Vector2D latticePoint(const Vector2D& b1, const Vector2D& b2, int a, int b) {
    return b1 * a + b2 * b;
}

void printSeparator() {
    cout << string(60, '=') << endl;
}

void demonstrateLattice() {


    Vector2D b1(3, 1);
    Vector2D b2(1, 2);

    cout << "\nBasis vectors:" << endl;
    cout << "b1 = "; b1.print(); cout << endl;
    cout << "b2 = "; b2.print(); cout << endl;

    cout << "\nLattice = all integer combinations of basis vectors" << endl;
    cout << "Examples of lattice points:" << endl;

    for (int i = -1; i <= 1; i++) {
        for (int j = -1; j <= 1; j++) {
            Vector2D point = latticePoint(b1, b2, i, j);
            cout << "  " << i << "*b1 + " << j << "*b2 = ";
            point.print();
            cout << endl;
        }
    }
}

void demonstrateSVP() {
    printSeparator();
    cout << "SHORTEST VECTOR PROBLEM (SVP)" << endl;
    printSeparator();

    Vector2D b1(6, 2);
    Vector2D b2(3, 7);

    cout << "\nLattice Basis:" << endl;
    cout << "b1 = "; b1.print(); cout << endl;
    cout << "b2 = "; b2.print(); cout << endl;

    cout << "\nGOAL: Find the shortest non-zero lattice vector" << endl;
    cout << "\nTrying different combinations:" << endl;

    // Store vectors with their info
    struct VectorInfo {
        Vector2D v;
        double length;
        int a, b;

        bool operator<(const VectorInfo& other) const {
            return length < other.length;
        }
    };

    vector<VectorInfo> vectors;

    // Generate lattice vectors
    for (int a = -3; a <= 3; a++) {
        for (int b = -3; b <= 3; b++) {
            if (a == 0 && b == 0) continue; // Skip zero vector

            Vector2D v = latticePoint(b1, b2, a, b);
            vectors.push_back({v, v.length(), a, b});
        }
    }

    // Sort by length
    sort(vectors.begin(), vectors.end());

    // Show shortest 5
    cout << "\nShortest vectors found:" << endl;
    for (int i = 0; i < min(5, (int)vectors.size()); i++) {
        cout << "  " << vectors[i].a << "*b1 + " << vectors[i].b << "*b2 = ";
        vectors[i].v.print();
        cout << ", length = " << fixed << setprecision(2) << vectors[i].length << endl;
    }

    cout << "\nShortest vector: ";
    vectors[0].v.print();
    cout << endl;
    cout << "Length: " << fixed << setprecision(2) << vectors[0].length << endl;
}

void demonstrateCVP() {
    printSeparator();
    cout << "CLOSEST VECTOR PROBLEM (CVP)" << endl;
    printSeparator();

    Vector2D b1(4, 0);
    Vector2D b2(2, 5);
    Vector2D target(7, 8);

    cout << "\nLattice Basis:" << endl;
    cout << "b1 = "; b1.print(); cout << endl;
    cout << "b2 = "; b2.print(); cout << endl;
    cout << "\nTarget point (not in lattice): ";
    target.print();
    cout << endl;

    cout << "\nGOAL: Find the lattice vector closest to target" << endl;
    cout << "\nTrying different lattice points:" << endl;

    struct CandidateInfo {
        Vector2D v;
        double distance;
        int a, b;

        bool operator<(const CandidateInfo& other) const {
            return distance < other.distance;
        }
    };

    vector<CandidateInfo> candidates;

    // Try different combinations
    for (int a = -2; a <= 4; a++) {
        for (int b = -2; b <= 4; b++) {
            Vector2D v = latticePoint(b1, b2, a, b);
            double dist = (target - v).length();
            candidates.push_back({v, dist, a, b});
        }
    }

    // Sort by distance
    sort(candidates.begin(), candidates.end());

    // Show closest 5
    cout << "\nClosest lattice points:" << endl;
    for (int i = 0; i < min(5, (int)candidates.size()); i++) {
        cout << "  " << candidates[i].a << "*b1 + " << candidates[i].b << "*b2 = ";
        candidates[i].v.print();
        cout << ", distance = " << fixed << setprecision(2) << candidates[i].distance << endl;
    }

    cout << "\nClosest vector: ";
    candidates[0].v.print();
    cout << endl;
    cout << "Distance to target: " << fixed << setprecision(2) << candidates[0].distance << endl;
}

int main() {

    printSeparator();

    demonstrateLattice();
    cout << endl;

    demonstrateSVP();
    cout << endl;

    demonstrateCVP();

    return 0;
}